import 'dart:async';

import 'package:camera/camera.dart' show CameraPreview;
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/scan_reader.dart';
import 'package:ordo/features/stock/presentation/digits_reader.dart';
import 'package:ordo/features/stock/presentation/scan_frame.dart';
import 'package:ordo/features/stock/presentation/scan_overlay.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

final _log = Logger('scanner');

/// Звук и вибрация после скана: продавец не смотрит в экран в серии.
Future<void> scanFeedback({required bool ok}) async {
  if (ok) {
    await HapticFeedback.mediumImpact();
    await SystemSound.play(SystemSoundType.click);
  } else {
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await HapticFeedback.heavyImpact();
  }
}

/// Единственный сканер приложения: касса, приход, ревизия, перемещение.
///
/// Сам разбирается, где на коробке IMEI, а где штрихкод ([ScanReader]).
/// Нет штрихкода — в том же окне читает цифры. Работает без интернета.
/// Когда экран закрыт другим или приложение свёрнуто, камеру отпускает.
class CodeScanner extends StatefulWidget {
  const new({
    required this.onRead,
    this.paused = false,
    this.hits = 0,
    this.hint,
    this.onCollapse,
    super.key,
  });

  /// Сколько экранов сейчас держат камеру сами (видеокружок в чате).
  /// Пока больше нуля, сканер камеру отпускает: две открытые камеры
  /// в одном приложении Android не даёт.
  static final cameraTakenOver = ValueNotifier<int>(0);

  final Future<void> Function(ScanRead read) onRead;

  /// Пока показана карточка, новые сканы не принимаем.
  final bool paused;

  /// Принято кодов: прицел подтверждает каждый.
  final int hits;

  /// Подсказка под прицелом вместо обычной.
  final String? hint;

  /// Свернуть камеру. `null` — кнопки нет.
  final VoidCallback? onCollapse;

  @override
  State<CodeScanner> createState() => _CodeScannerState();
}

class _CodeScannerState extends State<CodeScanner> with WidgetsBindingObserver {
  final _codes = MobileScannerController(
    autoStart: false,
    // Повторы убирает ScanReader: встроенный фильтр навсегда забывал коды
    // коробки, которые не успели пригодиться с первого кадра.
    detectionTimeoutMs: 120,
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.itf14,
      BarcodeFormat.qrCode,
      BarcodeFormat.dataMatrix,
    ],
  );
  late final _digits = DigitsReader(
    onImeis: (imeis) => _feed([for (final i in imeis) i.value]),
  );
  final _reader = ScanReader();

  ScanSource _source = ScanSource.codes;

  /// Какая камера открыта на самом деле. `null` — ни одной.
  ScanSource? _live;

  /// Не открылась и после повторов. Пока пробуем, человеку не жалуемся.
  _Problem? _problem;

  /// Камеры открываются и закрываются строго по очереди. Очередь общая:
  /// устройство одно, а экранов со сканером может быть два.
  static Future<void> _queue = Future.value();

  /// Кто сейчас держит камеру.
  static _CodeScannerState? _owner;
  Timer? _settle;
  Timer? _lost;
  bool _busy = false;
  bool _torch = false;
  bool _suggestDigits = false;
  bool _onTop = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    CodeScanner.cameraTakenOver.addListener(_sync);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _onTop = ModalRoute.of(context)?.isCurrent ?? true;
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _sync();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    CodeScanner.cameraTakenOver.removeListener(_sync);
    _settle?.cancel();
    _lost?.cancel();
    // Открытие могло ещё идти: закрываем после него.
    _enqueue(() async {
      await _release();
      await _codes.dispose();
      _digits.dispose();
    });
    super.dispose();
  }

  bool get _wanted =>
      mounted &&
      _onTop &&
      CodeScanner.cameraTakenOver.value == 0 &&
      (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) ==
          AppLifecycleState.resumed;

  void _sync() => _enqueue(_apply);

  void _enqueue(Future<void> Function() step) => _queue = _queue
      .then((_) => step())
      .catchError((Object error, StackTrace stack) {
        _log.warning('Камера не переключилась', error, stack);
      });

  Future<void> _apply() async {
    final want = _wanted ? _source : null;
    if (want == _live) return;
    await _release();
    if (!mounted || want == null) return;
    // Экран продажи ещё уезжает, а приход уже открылся: камера одна.
    if (_owner != null && _owner != this) await _owner!._release();
    _owner = this;
    var problem = await _open(want);
    for (var left = 2; problem == _Problem.busy && left > 0; left--) {
      // Прежняя камера отпускает устройство не мгновенно.
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted || !_wanted || _source != want) break;
      problem = await _open(want);
    }
    if (problem == null) _live = want;
    if (!mounted) return;
    setState(() => _problem = problem);
    // Пока открывали, источник сменили: доводим до нужного.
    if ((_wanted ? _source : null) != want) return _sync();
    if (problem == null) _watchForLost();
  }

  /// `null` — камера работает.
  Future<_Problem?> _open(ScanSource source) async {
    if (source == ScanSource.digits) {
      await _digits.open();
      return _digits.failed ? _Problem.busy : null;
    }
    try {
      await _codes.start();
    } on MobileScannerException catch (error, stack) {
      _log.warning('Камера не открылась', error, stack);
      return _Problem.of(error);
    }
    final error = _codes.value.error;
    return error == null ? null : _Problem.of(error);
  }

  Future<void> _release() async {
    switch (_live) {
      case ScanSource.codes:
        await _codes.stop();
      case ScanSource.digits:
        await _digits.close();
      case null:
    }
    _live = null;
    _torch = false;
    if (_owner == this) _owner = null;
    if (mounted) setState(() {});
  }

  /// Давно ничего не читается — подсказываем про цифры.
  void _watchForLost() {
    _lost?.cancel();
    if (_suggestDigits) setState(() => _suggestDigits = false);
    if (_source == ScanSource.digits) return;
    _lost = Timer(const Duration(seconds: 6), () {
      if (mounted && !widget.paused) setState(() => _suggestDigits = true);
    });
  }

  void _setSource(ScanSource source) {
    if (source == _source) return;
    unawaited(HapticFeedback.selectionClick());
    _reader
      ..skip()
      ..digits = source == ScanSource.digits;
    setState(() {
      _source = source;
      _problem = null;
    });
    _sync();
  }

  Future<void> _toggleTorch() async {
    final on = !_torch;
    if (_live == ScanSource.digits) {
      await _digits.setTorch(on: on);
    } else {
      await _codes.toggleTorch();
    }
    if (mounted) setState(() => _torch = on);
  }

  void _feed(List<String> codes) {
    if (!mounted) return;
    if (widget.paused || _busy) return _reader.skip();
    final now = DateTime.now();
    if (_reader.add(codes, now) case final read?) {
      unawaited(_give(read));
      return;
    }
    // Коробку могли уже убрать: накопленное отдаём по часам.
    _settle?.cancel();
    _settle = Timer(
      _reader.digits ? ScanReader.longest : ScanReader.settle,
      () {
        if (!mounted || widget.paused || _busy) return;
        if (_reader.flush(DateTime.now()) case final read?) {
          unawaited(_give(read));
        }
      },
    );
  }

  Future<void> _give(ScanRead read) async {
    _settle?.cancel();
    _busy = true;
    _watchForLost();
    try {
      await widget.onRead(read);
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final digits = _source == ScanSource.digits;
    return ColoredBox(
      color: OrdoColors.night,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedOpacity(
            // Смена камеры: темнеет и проявляется, а не моргает чёрным.
            opacity: _live == null
                ? 0
                : widget.paused
                ? 0.45
                : 1,
            duration: OrdoMotion.of(context, OrdoMotion.base),
            child: digits ? _digitsView() : _codesView(),
          ),
          // Края темнее: белый текст читается и на светлой коробке.
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: OrdoGradients.camera),
            ),
          ),
          if (_problem case final problem?)
            ScanProblem(
              problem == _Problem.denied
                  ? l10n.scannerNoPermission
                  : l10n.scannerUnavailable,
            )
          else
            IgnorePointer(
              child: Padding(
                // Прицел стоит над подсказкой и кнопками.
                padding: const EdgeInsets.only(bottom: ScanOverlay.height),
                child: LayoutBuilder(
                  builder: (context, box) => Center(
                    child: ScanFrame(
                      size: Size(
                        (box.maxWidth * 0.78).clamp(0, 320),
                        (box.maxHeight * 0.7).clamp(0, 190),
                      ),
                      paused: widget.paused || _live == null,
                      hits: widget.hits,
                    ),
                  ),
                ),
              ),
            ),
          ScanOverlay(
            source: _source,
            onSource: _setSource,
            onCollapse: widget.onCollapse,
            torch: _torch,
            onTorch: _live == null ? null : _toggleTorch,
            hint: widget.paused
                ? l10n.scanAnswerBelow
                : _suggestDigits
                ? l10n.scanTryDigits
                : digits
                ? l10n.scanDigitsHint
                : widget.hint ?? l10n.scanCodesHint,
            attention: _suggestDigits || widget.paused,
          ),
        ],
      ),
    );
  }

  Widget _codesView() => MobileScanner(
    controller: _codes,
    useAppLifecycleState: false,
    placeholderBuilder: (_) => const SizedBox.expand(),
    onDetect: (capture) =>
        _feed([for (final b in capture.barcodes) ?b.rawValue]),
    // Ошибку показывает сам сканер: после повторов, а не на каждый сбой.
    errorBuilder: (_, _) => const SizedBox.expand(),
  );

  Widget _digitsView() => ListenableBuilder(
    listenable: _digits,
    builder: (context, _) {
      final camera = _digits.camera;
      if (camera == null || !camera.value.isInitialized) {
        return const SizedBox.expand();
      }
      // Картинка заполняет окно целиком, лишнее обрезается.
      final size = camera.value.previewSize!;
      return ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: size.shortestSide,
            height: size.longestSide,
            child: CameraPreview(camera),
          ),
        ),
      );
    },
  );
}

enum _Problem {
  denied,
  busy;

  static _Problem of(MobileScannerException error) =>
      error.errorCode == MobileScannerErrorCode.permissionDenied
      ? denied
      : busy;
}
