import 'dart:async';

import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:ordo/features/assistant/data/assistant_intro_store.dart';
import 'package:ordo/features/assistant/data/device_speech_input.dart';
import 'package:ordo/features/assistant/domain/assistant_briefing.dart';
import 'package:ordo/features/assistant/domain/assistant_command.dart';
import 'package:ordo/features/assistant/domain/assistant_intro_repository.dart';
import 'package:ordo/features/assistant/domain/assistant_result.dart';
import 'package:ordo/features/assistant/domain/assistant_task.dart';
import 'package:ordo/features/assistant/domain/run_assistant_task.dart';
import 'package:ordo/features/assistant/domain/speech_input.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/catalog/catalog.dart';
import 'package:ordo/features/fines/fines.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/team/team.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'assistant_view_model.g.dart';

final _log = Logger('assistant');

@Riverpod(keepAlive: true)
AssistantIntroRepository assistantIntroRepository(Ref ref) =>
    const AssistantIntroStore();

@riverpod
RunAssistantTask runAssistantTask(Ref ref) => RunAssistantTask(
  stock: ref.watch(stockRepositoryProvider),
  sales: ref.watch(saleRepositoryProvider),
  fines: ref.watch(fineRepositoryProvider),
  catalog: ref.watch(catalogRepositoryProvider),
  shifts: ref.watch(shiftRepositoryProvider),
  now: DateTime.now,
);

@Riverpod(keepAlive: true)
SpeechInput speechInput(Ref ref) => DeviceSpeechInput();

/// «Турбо» или «Обычный»: выбор помнит телефон.
@Riverpod(keepAlive: true)
class AssistantTurbo extends _$AssistantTurbo {
  @override
  bool build() {
    unawaited(Future(_load));
    return false;
  }

  Future<void> _load() async {
    try {
      final saved = await ref.read(assistantIntroRepositoryProvider).isTurbo();
      if (ref.mounted) state = saved;
    } on Object catch (error, stack) {
      _log.warning('Режим помощника не прочитался', error, stack);
    }
  }

  Future<void> set({required bool turbo}) async {
    state = turbo;
    try {
      await ref.read(assistantIntroRepositoryProvider).setTurbo(value: turbo);
    } on Object catch (error, stack) {
      _log.warning('Режим помощника не записался', error, stack);
    }
  }
}

/// С чем встретить: имя, касса и заказ, который пора сделать.
@riverpod
Future<AssistantBriefing> assistantBriefing(Ref ref) async {
  final location = ref.watch(currentLocationProvider);
  final userId = ref.watch(currentUserIdProvider);
  if (location == null) return const AssistantBriefing();
  final run = ref.watch(runAssistantTaskProvider);
  final manager = await ref.watch(isManagerProvider.future);
  final team = await ref.watch(teamMembersProvider(location.orgId).future);
  final me = team.where((m) => userId != null && m.userId == userId);
  bool? cashOk;
  if (manager) {
    final now = DateTime.now();
    // Смену не закрывали — не обещаем, что касса сошлась.
    cashOk = await ref
        .watch(shiftRepositoryProvider)
        .watchLastCheck(location.id, DateTime(now.year, now.month, now.day - 1))
        .first;
  }
  return AssistantBriefing(
    name: me.firstOrNull?.name?.split(' ').first,
    cashOk: cashOk,
    orders: manager ? await run.orders() : const [],
  );
}

enum AssistantStage { loading, intro, home, listening, working, done }

/// Почему голос не получился.
enum SpeechTrouble { denied, silent }

@immutable
final class AssistantState {
  const new({
    this.stage = AssistantStage.loading,
    this.phrase = '',
    this.result,
    this.steps = const [],
    this.trouble,
    this.next = const [],
  });

  final AssistantStage stage;

  /// Что попросили: остаётся на экране над ответом.
  final String phrase;
  final AssistantResult? result;

  /// Что уже сделано.
  final List<AssistantStep> steps;
  final SpeechTrouble? trouble;

  /// Остальные дела из той же фразы, по порядку.
  final List<String> next;
}

@riverpod
class AssistantViewModel extends _$AssistantViewModel {
  /// Номер поручения: ответ на прежнее не затирает новое.
  int _request = 0;
  StreamSubscription<SpeechEvent>? _speech;

  /// Чек, который помощник отложил последним.
  HeldCart? _held;

  @override
  AssistantState build() {
    // Держим точку загруженной: поручение читает её в момент вопроса.
    ref
      ..listen(currentLocationProvider, (_, _) {})
      ..listen(isManagerProvider, (_, _) {});
    unawaited(Future(_loadIntro));
    ref.onDispose(() => unawaited(_speech?.cancel()));
    return const AssistantState();
  }

  Future<void> _loadIntro() async {
    var seen = true;
    try {
      seen = await ref.read(assistantIntroRepositoryProvider).isSeen();
    } on Object catch (error, stack) {
      _log.warning('Метка знакомства не прочиталась', error, stack);
    }
    if (!ref.mounted || state.stage != AssistantStage.loading) return;
    state = AssistantState(
      stage: seen ? AssistantStage.home : AssistantStage.intro,
    );
  }

  Future<void> finishIntro() async {
    state = const AssistantState(stage: AssistantStage.home);
    try {
      await ref.read(assistantIntroRepositoryProvider).markSeen();
    } on Object catch (error, stack) {
      _log.warning('Метка знакомства не записалась', error, stack);
    }
  }

  /// Слушать голос. Слова появляются на экране по мере речи.
  void listen() {
    if (state.stage == AssistantStage.listening) return;
    _request++;
    state = const AssistantState(stage: AssistantStage.listening);
    final speech = ref.read(speechInputProvider);
    unawaited(_speech?.cancel());
    _speech = speech.listen().listen((event) {
      if (!ref.mounted || state.stage != AssistantStage.listening) return;
      switch (event) {
        case SpeechDenied():
          state = const AssistantState(
            stage: AssistantStage.home,
            trouble: SpeechTrouble.denied,
          );
        case SpeechWords(:final text, done: true) when text.trim().isEmpty:
          state = const AssistantState(
            stage: AssistantStage.home,
            trouble: SpeechTrouble.silent,
          );
        case SpeechWords(:final text, done: true):
          unawaited(ask(text));
        case SpeechWords(:final text):
          state = AssistantState(stage: AssistantStage.listening, phrase: text);
      }
    });
  }

  /// Закончить диктовку: то, что расслышали, становится поручением.
  void stopListening() => unawaited(ref.read(speechInputProvider).stop());

  /// Следующее дело из фразы «сделай то и это».
  void continueNext() {
    final [first, ...rest] = state.next;
    unawaited(_run(first, rest));
  }

  /// «Включить Турбо» под поручением, которое без него не выполнить.
  Future<void> askInTurbo() async {
    final phrase = state.phrase;
    unawaited(ref.read(assistantTurboProvider.notifier).set(turbo: true));
    await ask(phrase);
  }

  /// Человек сказал «да»: записываем и говорим, что вышло.
  Future<void> confirm(AssistantChange change) async {
    if (state.result is! ConfirmResult) return;
    final request = ++_request;
    final AssistantState(:phrase, :steps, :next) = state;
    // Сразу уходим с вопроса: второе касание «Да» не запишет дважды.
    state = AssistantState(stage: AssistantStage.working, phrase: phrase);
    AssistantResult result;
    try {
      result = await ref
          .read(runAssistantTaskProvider)
          .apply(change, ref.read(currentLocationProvider));
    } on Object catch (error, stack) {
      _log.severe('Изменение не записалось', error, stack);
      result = const NotReadyResult();
    }
    if (!ref.mounted || request != _request) return;
    state = AssistantState(
      stage: AssistantStage.done,
      phrase: phrase,
      result: result,
      steps: steps,
      next: next,
    );
  }

  Future<void> ask(String phrase) async {
    final parts = ref.read(assistantTurboProvider)
        ? splitPhrase(phrase)
        : [phrase.trim()];
    if (parts.isEmpty || parts.first.isEmpty) return;
    await _run(parts.first, parts.sublist(1));
  }

  Future<void> _run(String text, List<String> next) async {
    // О снятых бронях уже сказали на главном экране.
    ref.read(expiredHoldsProvider.notifier).clear();
    final request = ++_request;
    state = AssistantState(stage: AssistantStage.working, phrase: text);
    AssistantResult result;
    final steps = <AssistantStep>[];
    try {
      final task = AssistantTask.parse(text);
      final run = ref.read(runAssistantTaskProvider);
      result = await run(
        task,
        ref.read(currentLocationProvider),
        turbo: ref.read(assistantTurboProvider),
        manager: task.needsTurbo && await ref.read(isManagerProvider.future),
        onStep: (step) {
          // Вторая попытка поиска заменяет первую, а не дописывается.
          if (step is FoundStep) steps.removeWhere((s) => s is FoundStep);
          steps.add(step);
          if (!ref.mounted || request != _request) return;
          state = AssistantState(
            stage: AssistantStage.working,
            phrase: text,
            steps: List.of(steps),
          );
        },
      );
    } on Object catch (error, stack) {
      _log.severe('Поручение не выполнилось', error, stack);
      result = const NotReadyResult();
    }
    if (!ref.mounted || request != _request) return;
    state = AssistantState(
      stage: AssistantStage.done,
      phrase: text,
      result: result,
      steps: steps,
      next: next,
    );
    // Выбирать не из чего: откладываем сразу.
    if (result case HoldResult(:final items) when items.length == 1) {
      hold(items.single);
    }
  }

  /// Отложить выбранный товар чеком в кассе.
  void hold(ShelfItem item) {
    final result = state.result;
    if (result is! HoldResult) return;
    final until = holdUntil(DateTime.now());
    _held = ref
        .read(cashierViewModelProvider.notifier)
        .holdItem(
          item.variant,
          unitId: item.unitId,
          imei: item.imei,
          customer: result.customer,
          until: until,
        );
    state = AssistantState(
      stage: AssistantStage.done,
      phrase: state.phrase,
      next: state.next,
      steps: [...state.steps, HeldStep(until), const MessageStep()],
      result: HeldResult(
        item,
        place: result.place,
        until: until,
        customer: result.customer,
      ),
    );
  }

  /// Отменить последнюю бронь и вернуться в начало.
  void cancelHold() {
    if (_held case final held?) {
      ref.read(cashierViewModelProvider.notifier).releaseHeld(held);
      _held = null;
    }
    reset();
  }

  void reset() {
    if (state.stage == AssistantStage.listening) {
      unawaited(ref.read(speechInputProvider).cancel());
    }
    _request++;
    state = const AssistantState(stage: AssistantStage.home);
  }
}
