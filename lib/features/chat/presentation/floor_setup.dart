import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_screen.dart';
import 'package:ordo/features/chat/presentation/contact_list.dart';
import 'package:ordo/features/chat/presentation/floor_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Группа этажа: создать свою или войти по коду соседа.
class FloorSetupScreen extends ConsumerStatefulWidget {
  const new({this.onlyJoin = false, super.key});

  /// Только вход по коду: в любую группу, куда позвали.
  final bool onlyJoin;

  @override
  ConsumerState<FloorSetupScreen> createState() => _FloorSetupState();
}

class _FloorSetupState extends ConsumerState<FloorSetupScreen> {
  final _title = TextEditingController();
  final _code = TextEditingController();
  var _busy = false;
  late bool _joining = widget.onlyJoin;

  @override
  void dispose() {
    _title.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<Result<String, ChatFailure>> Function() action,
    String fallbackTitle,
  ) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final result = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        finishNewChat(
          context,
          ChatScreen(chatId: value, fallbackTitle: fallbackTitle),
        );
      case Err(:final failure):
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(floorErrorText(l10n, failure))),
          );
    }
  }

  Future<void> _create() {
    final title = _title.text.trim();
    return _run(() async {
      final result = await ref.read(floorRepositoryProvider).createFloor(title);
      return switch (result) {
        Ok(:final value) => Ok(value.chatId),
        Err(:final failure) => Err(failure),
      };
    }, title);
  }

  Future<void> _join() {
    final l10n = AppLocalizations.of(context);
    return _run(
      () => ref.read(floorRepositoryProvider).joinFloor(_code.text),
      l10n.chatFloor,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final field = _joining ? _code : _title;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.onlyJoin ? l10n.floorJoinTab : l10n.chatFloor),
      ),
      bottomNavigationBar: OrdoBottomAction(
        child: ListenableBuilder(
          listenable: field,
          builder: (_, _) => OrdoButton(
            label: _joining ? l10n.chatFloorJoin : l10n.chatFloorCreate,
            loading: _busy,
            onPressed: field.text.trim().length < (_joining ? 4 : 1)
                ? null
                : (_joining ? _join : _create),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
        children: [
          if (!widget.onlyJoin)
            OrdoSegmentedControl(
              segments: [
                OrdoSegment(value: false, label: l10n.floorCreateTab),
                OrdoSegment(value: true, label: l10n.floorJoinTab),
              ],
              selected: _joining,
              onChanged: (value) => setState(() => _joining = value),
            ),
          const SizedBox(height: OrdoSpacing.xlg),
          AnimatedSwitcher(
            duration: OrdoMotion.of(context, OrdoMotion.fast),
            child: OrdoTextField(
              key: ValueKey(_joining),
              controller: field,
              label: _joining ? l10n.chatFloorCodeHint : l10n.chatFloorName,
              hint: _joining ? null : l10n.chatFloorNameHint,
            ),
          ),
          const SizedBox(height: OrdoSpacing.md),
          Text(
            widget.onlyJoin ? l10n.joinCodeHelp : l10n.chatFloorHelp,
            style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
          ),
        ],
      ),
    );
  }
}
