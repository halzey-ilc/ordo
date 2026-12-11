import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_screen.dart';
import 'package:ordo/features/chat/presentation/floor_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Группа этажа в «Новом чате»: создать свою или войти по коду соседа.
class FloorSetup extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<FloorSetup> createState() => _FloorSetupState();
}

class _FloorSetupState extends ConsumerState<FloorSetup> {
  final _title = TextEditingController();
  final _code = TextEditingController();
  var _busy = false;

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
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) =>
                ChatScreen(chatId: value, fallbackTitle: fallbackTitle),
          ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: OrdoSpacing.md),
        Text(
          l10n.chatFloorHelp,
          style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
        ),
        const SizedBox(height: OrdoSpacing.md),
        OrdoTextField(
          controller: _title,
          label: l10n.chatFloorName,
          hint: l10n.chatFloorNameHint,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: OrdoSpacing.md),
        OrdoButton(
          label: l10n.chatFloorCreate,
          loading: _busy,
          onPressed: _busy || _title.text.trim().isEmpty ? null : _create,
        ),
        OrdoSectionHeader(l10n.chatFloorJoin),
        OrdoTextField(
          controller: _code,
          label: l10n.chatFloorCodeHint,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: OrdoSpacing.md),
        OrdoButton.secondary(
          label: l10n.chatFloorJoin,
          onPressed: _busy || _code.text.trim().length < 4 ? null : _join,
        ),
      ],
    );
  }
}
