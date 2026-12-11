import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/presentation/chat_screen.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/floor_setup.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

enum _Mode { direct, group, floor }

/// Новый чат (F-23): личный — одним нажатием на коллегу, группа — отметить
/// людей и дать название.
class NewChatScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends ConsumerState<NewChatScreen> {
  _Mode _mode = _Mode.direct;
  final _picked = <String>{};
  final _title = TextEditingController();
  var _busy = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  String _roleText(AppLocalizations l10n, String role) => switch (role) {
    'owner' => l10n.chatRoleOwner,
    'admin' => l10n.chatRoleAdmin,
    _ => l10n.chatRoleSeller,
  };

  Future<void> _create(List<String> members, String fallbackTitle) async {
    final l10n = AppLocalizations.of(context);
    final title = _mode == _Mode.group ? _title.text.trim() : null;
    setState(() => _busy = true);
    final result = await ref
        .read(chatRepositoryProvider)
        .create(memberIds: members, title: title);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ChatScreen(
              chatId: value,
              fallbackTitle: title ?? fallbackTitle,
            ),
          ),
        );
      case Err(:final failure):
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(chatErrorText(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contacts = ref.watch(chatContactsProvider);
    final group = _mode == _Mode.group;
    final ready = !_busy && _picked.isNotEmpty && _title.text.trim().isNotEmpty;
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
          children: [
            ChatBackButton(label: l10n.chatTitle),
            Text(l10n.chatNew, style: OrdoTypography.largeTitle),
            const SizedBox(height: OrdoSpacing.md),
            OrdoSegmentedControl<_Mode>(
              segments: [
                OrdoSegment(value: _Mode.direct, label: l10n.chatDirect),
                OrdoSegment(value: _Mode.group, label: l10n.chatGroup),
                OrdoSegment(value: _Mode.floor, label: l10n.chatFloor),
              ],
              selected: _mode,
              onChanged: (mode) => setState(() => _mode = mode),
            ),
            if (group) ...[
              const SizedBox(height: OrdoSpacing.md),
              OrdoTextField(
                controller: _title,
                label: l10n.chatGroupName,
                hint: l10n.chatGroupNameHint,
                onChanged: (_) => setState(() {}),
              ),
            ],
            if (_mode == _Mode.floor) const FloorSetup(),
            if (_mode != _Mode.floor) ...[
              OrdoSectionHeader(l10n.chatMyTeam),
              ...switch (contacts) {
                AsyncData(:final value) when value.isEmpty => [
                  OrdoEmptyState(
                    icon: Icons.group_add_outlined,
                    title: l10n.chatNoContacts,
                    message: l10n.chatNoContactsHint,
                  ),
                ],
                AsyncData(:final value) => [
                  OrdoGroup(
                    margin: EdgeInsets.zero,
                    children: [
                      for (final c in value)
                        OrdoRow(
                          leading: OrdoAvatar(c.name ?? l10n.chatNoName),
                          title: c.name ?? l10n.chatNoName,
                          subtitle: '${_roleText(l10n, c.role)} · ${c.orgName}',
                          trailing: group
                              ? Checkbox(
                                  value: _picked.contains(c.userId),
                                  onChanged: (_) => _toggle(c.userId),
                                )
                              : null,
                          onTap: _busy
                              ? null
                              : group
                              ? () => _toggle(c.userId)
                              : () => _create([
                                  c.userId,
                                ], c.name ?? l10n.chatNoName),
                        ),
                    ],
                  ),
                ],
                AsyncError(:final error) => [
                  OrdoEmptyState(
                    icon: Icons.cloud_off_outlined,
                    tone: OrdoStateTone.offline,
                    title: chatErrorText(l10n, error),
                    actions: [
                      OrdoButton.secondary(
                        label: l10n.marketRetry,
                        onPressed: () => ref.invalidate(chatContactsProvider),
                      ),
                    ],
                  ),
                ],
                _ => [
                  const Padding(
                    padding: EdgeInsets.all(OrdoSpacing.xl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              },
              const SizedBox(height: OrdoSpacing.md),
              Text(
                l10n.chatNoClientsInGroups,
                style: OrdoTypography.footnote.copyWith(
                  color: OrdoColors.muted,
                ),
              ),
            ],
            const SizedBox(height: OrdoSpacing.lg),
          ],
        ),
      ),
      bottomNavigationBar: group
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OrdoSpacing.screen,
                  OrdoSpacing.sm,
                  OrdoSpacing.screen,
                  OrdoSpacing.lg,
                ),
                child: OrdoButton(
                  label: l10n.chatCreateGroup(_picked.length + 1),
                  loading: _busy,
                  onPressed: ready
                      ? () => _create(_picked.toList(), _title.text.trim())
                      : null,
                ),
              ),
            )
          : null,
    );
  }

  void _toggle(String id) => setState(
    () => _picked.contains(id) ? _picked.remove(id) : _picked.add(id),
  );
}
