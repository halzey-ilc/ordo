import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_screen.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/contact_list.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Название и фото группы: последний шаг создания или правка готовой.
class GroupFormScreen extends ConsumerStatefulWidget {
  const new create({required List<ChatContact> this.people, super.key})
    : chat = null;

  const new edit({required ChatSummary this.chat, super.key}) : people = null;

  final List<ChatContact>? people;
  final ChatSummary? chat;

  @override
  ConsumerState<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends ConsumerState<GroupFormScreen> {
  late final _title = TextEditingController(text: widget.chat?.title);
  Uint8List? _photo;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final bytes = await pickAvatarBytes(context);
    if (bytes != null && mounted) setState(() => _photo = bytes);
  }

  /// Файл кладём в свою папку: оттуда он уйдёт на сервер, даже если сети
  /// сейчас нет.
  Future<String?> _savePhoto() async {
    final bytes = _photo;
    final me = ref.read(currentUserIdProvider);
    if (bytes == null || me == null) return null;
    return await ref.read(avatarStoreProvider).save(me, bytes);
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final chats = ref.read(chatRepositoryProvider);
    final title = _title.text.trim();
    setState(() => _busy = true);
    final Result<String, ChatFailure> result;
    if (widget.chat case final chat?) {
      result = switch (await chats.updateGroup(
        chat.id,
        title: title,
        photoPath: await _savePhoto(),
      )) {
        Ok() => Ok(chat.id),
        Err(:final failure) => Err(failure),
      };
    } else {
      result = await chats.create(
        memberIds: [for (final p in widget.people!) p.userId],
        title: title,
      );
      if (result case Ok(:final value) when _photo != null) {
        // Группа уже есть: не вышло с фото — его поставят позже.
        await chats.updateGroup(value, photoPath: await _savePhoto());
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok() when widget.chat != null:
        Navigator.of(context).pop();
      case Ok(:final value):
        finishNewChat(context, ChatScreen(chatId: value, fallbackTitle: title));
      case Err(:final failure):
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(chatErrorText(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final people = widget.people;
    final editing = widget.chat != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? l10n.groupEditTitle : l10n.groupNewTitle),
      ),
      bottomNavigationBar: OrdoBottomAction(
        child: ListenableBuilder(
          listenable: _title,
          builder: (_, _) => OrdoButton(
            label: editing ? l10n.commonSave : l10n.groupCreate,
            loading: _busy,
            onPressed: _title.text.trim().isEmpty ? null : _submit,
          ),
        ),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: OrdoSpacing.lg),
        children: [
          const SizedBox(height: OrdoSpacing.sm),
          Center(
            child: ListenableBuilder(
              listenable: _title,
              builder: (_, _) => AvatarPicker(
                name: _title.text.trim(),
                path: widget.chat?.photoPath,
                bytes: _photo,
                label: _photo == null && widget.chat?.photoPath == null
                    ? l10n.groupPhotoAdd
                    : l10n.groupPhotoChange,
                onTap: _pickPhoto,
              ),
            ),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
            child: OrdoTextField(
              controller: _title,
              label: l10n.chatGroupName,
              hint: l10n.chatGroupNameHint,
              autofocus: true,
            ),
          ),
          if (people != null) ...[
            OrdoSectionHeader(l10n.groupPeople(people.length + 1)),
            OrdoGroup(
              children: [
                for (final p in people)
                  OrdoRow(
                    leading: PersonAvatar(
                      p.name ?? l10n.chatNoName,
                      path: p.avatarPath,
                    ),
                    title: p.name ?? l10n.chatNoName,
                    subtitle: '${contactRole(l10n, p.role)} ${p.orgName}',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
