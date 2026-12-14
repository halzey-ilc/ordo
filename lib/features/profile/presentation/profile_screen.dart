import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/profile/data/profile_providers.dart';
import 'package:ordo/features/profile/domain/profile.dart';
import 'package:ordo/features/profile/presentation/nickname_sheet.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

enum _PhotoAction { pick, open, delete }

/// «Мой профиль»: один и тот же у продавца и покупателя.
///
/// Фото и видимость меняются сразу, имя — кнопкой: на каждой букве
/// профиль не должен меняться у всех собеседников.
class ProfileScreen extends ConsumerStatefulWidget {
  const new({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
    rootNavigator: true,
  ).push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen()));

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();

  /// Имя подставляем один раз: синхронизация не должна стирать набранное.
  bool _filled = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _photo(Profile me) async {
    final l10n = AppLocalizations.of(context);
    final path = me.avatarPath;
    final action = path == null
        ? _PhotoAction.pick
        : await showOrdoMenu<_PhotoAction>(
            context,
            items: [
              OrdoMenuItem(
                value: _PhotoAction.open,
                icon: OrdoIcons.person,
                title: l10n.profilePhotoOpen,
              ),
              OrdoMenuItem(
                value: _PhotoAction.pick,
                icon: OrdoIcons.photoCameraOutlined,
                title: l10n.profilePhotoNew,
              ),
              OrdoMenuItem(
                value: _PhotoAction.delete,
                icon: OrdoIcons.deleteOutline,
                title: l10n.profilePhotoDelete,
                danger: true,
              ),
            ],
          );
    if (action == null || !mounted) return;
    final profiles = ref.read(profileRepositoryProvider);
    switch (action) {
      case _PhotoAction.open:
        await PersonAvatarView.open(context, path!);
      case _PhotoAction.delete:
        await profiles.setAvatar(null);
      case _PhotoAction.pick:
        final store = ref.read(avatarStoreProvider);
        final bytes = await pickAvatarBytes(context);
        if (bytes == null) return;
        await profiles.setAvatar(await store.save(me.id, bytes));
    }
  }

  Future<void> _copy(String nickname) async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: nickname));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.nicknameCopied)));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    await ref.read(profileRepositoryProvider).update(name: _name.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(myProfileProvider).value;
    if (me != null && !_filled) {
      _filled = true;
      _name.text = me.name ?? '';
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      bottomNavigationBar: me == null
          ? null
          : ListenableBuilder(
              listenable: _name,
              builder: (context, child) {
                final text = _name.text.trim();
                final changed =
                    text.isNotEmpty && text != (me.name ?? '').trim();
                // Кнопка есть, только когда есть что сохранять.
                return OrdoAnimatedSize(
                  alignment: Alignment.topCenter,
                  child: changed
                      ? child!
                      : const SizedBox(width: double.infinity),
                );
              },
              child: OrdoBottomAction(
                child: OrdoButton(label: l10n.commonSave, onPressed: _save),
              ),
            ),
      body: me == null
          ? const SizedBox.shrink()
          : ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
              children: [
                const SizedBox(height: OrdoSpacing.sm),
                Center(
                  child: AvatarPicker(
                    name: me.name ?? '',
                    path: me.avatarPath,
                    label: me.avatarPath == null
                        ? l10n.profilePhotoAdd
                        : l10n.profilePhotoChange,
                    onTap: () => _photo(me),
                  ),
                ),
                const SizedBox(height: OrdoSpacing.xlg),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.screen,
                  ),
                  child: OrdoTextField(
                    controller: _name,
                    label: l10n.profileName,
                    helperText: l10n.profileNameHint,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(Profile.maxName),
                    ],
                    textInputAction: TextInputAction.done,
                  ),
                ),
                const SizedBox(height: OrdoSpacing.lg),
                OrdoGroup(
                  children: [
                    OrdoRow(
                      leading: const OrdoIconTile(OrdoIcons.alternateEmail),
                      title: switch (me.nickname) {
                        final nick? => '@$nick',
                        null => l10n.nicknameAdd,
                      },
                      subtitle: me.nickname == null
                          ? l10n.nicknameAddHint
                          : l10n.nicknameLabel,
                      trailing: me.nickname == null
                          ? null
                          : IconButton(
                              tooltip: l10n.nicknameCopy,
                              onPressed: () => _copy('@${me.nickname}'),
                              icon: const Icon(
                                OrdoIcons.copyOutlined,
                                size: 20,
                                color: OrdoColors.primary,
                              ),
                            ),
                      onTap: () => showNicknameSheet(context, me.nickname),
                    ),
                    OrdoRow(
                      leading: const OrdoIconTile(OrdoIcons.callOutlined),
                      title: PhoneNumber.display(me.phone ?? ''),
                      subtitle: l10n.profilePhone,
                    ),
                  ],
                ),
                const SizedBox(height: OrdoSpacing.md),
                OrdoGroup(
                  children: [
                    OrdoRow(
                      title: l10n.profileFindable,
                      subtitle: me.findable
                          ? l10n.profileFindableOn
                          : l10n.profileFindableOff,
                      trailing: Switch(
                        value: me.findable,
                        onChanged: (value) => ref
                            .read(profileRepositoryProvider)
                            .update(findable: value),
                      ),
                    ),
                  ],
                ),
                OrdoSectionHeader(l10n.profileAsBuyer),
                OrdoGroup(
                  children: [
                    OrdoRow(
                      title: l10n.profileShow,
                      subtitle: me.showToShops
                          ? l10n.profileShowOn
                          : l10n.profileShowOff,
                      trailing: Switch(
                        value: me.showToShops,
                        onChanged: (value) => ref
                            .read(profileRepositoryProvider)
                            .update(showToShops: value),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
