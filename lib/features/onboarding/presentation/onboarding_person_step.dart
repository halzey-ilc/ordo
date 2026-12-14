import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/onboarding/presentation/onboarding_view_model.dart';
import 'package:ordo/features/onboarding/presentation/onboarding_widgets.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/profile/profile.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Как вас зовут?»: имя и фото, чтобы собеседники видели человека, а не
/// «Без имени». Фото можно пропустить, имя — нет.
///
/// Продавцу ещё телефон (подтверждённый) и ник (по желанию).
class OnboardingPersonStep extends ConsumerStatefulWidget {
  const new({this.onBack, this.onBuyer, super.key});

  final VoidCallback? onBack;

  /// Покупатель назвался: дальше Маркет.
  final VoidCallback? onBuyer;

  @override
  ConsumerState<OnboardingPersonStep> createState() =>
      _OnboardingPersonStepState();
}

class _OnboardingPersonStepState extends ConsumerState<OnboardingPersonStep> {
  final _name = TextEditingController();
  final _nickname = TextEditingController();

  @override
  void initState() {
    super.initState();
    final me = ref.read(myProfileProvider).value;
    _name.text = me?.name ?? '';
    _nickname.text = me?.nickname ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _nickname.dispose();
    super.dispose();
  }

  Future<void> _photo(Profile me) async {
    final store = ref.read(avatarStoreProvider);
    final profiles = ref.read(profileRepositoryProvider);
    final bytes = await pickAvatarBytes(context);
    if (bytes == null) return;
    await profiles.setAvatar(await store.save(me.id, bytes));
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    final done = await ref
        .read(onboardingViewModelProvider.notifier)
        .savePerson(name: _name.text, nickname: _nickname.text);
    if (done && mounted) widget.onBuyer?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(myProfileProvider).value;
    // Имя из Google или Telegram приходит с первой синхронизацией.
    ref.listen(myProfileProvider.select((p) => p.value?.name), (_, name) {
      if (_name.text.isEmpty && name != null) _name.text = name;
    });
    final state = ref.watch(onboardingViewModelProvider);
    final phone = ref.watch(currentUserProvider).value?.phone;
    final seller = state.seller;
    return ListenableBuilder(
      listenable: _name,
      builder: (context, _) {
        final name = _name.text.trim();
        final ready = name.isNotEmpty && (!seller || phone != null);
        return OnboardingStepLayout(
          content: [
            if (seller)
              OnboardingStepHeader(step: 1, total: 3, onBack: widget.onBack)
            else
              const SizedBox(height: OrdoSpacing.xxl),
            if (seller) const SizedBox(height: OrdoSpacing.xl),
            OrdoEntrance(
              child: Text(
                seller ? l10n.sellerPersonTitle : l10n.onboardingPersonTitle,
                style: OrdoTypography.largeTitle,
              ),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            OrdoEntrance(
              order: 1,
              child: Text(
                seller
                    ? l10n.sellerPersonSubtitle
                    : l10n.onboardingPersonSubtitle,
                style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
              ),
            ),
            const SizedBox(height: OrdoSpacing.xl),
            OrdoEntrance(
              order: 2,
              child: Center(
                child: AvatarPicker(
                  name: name,
                  path: me?.avatarPath,
                  label: me?.avatarPath == null
                      ? l10n.profilePhotoAdd
                      : l10n.profilePhotoChange,
                  onTap: me == null ? null : () => _photo(me),
                ),
              ),
            ),
            const SizedBox(height: OrdoSpacing.xl),
            OrdoEntrance(
              order: 3,
              child: OrdoTextField(
                controller: _name,
                label: seller ? l10n.sellerFullName : l10n.profileName,
                hint: seller ? l10n.sellerFullNameHint : null,
                autofillHints: const [AutofillHints.name],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(Profile.maxName),
                ],
                textInputAction: seller
                    ? TextInputAction.next
                    : TextInputAction.done,
                onSubmitted: seller || !ready
                    ? null
                    : (_) => unawaited(_next()),
              ),
            ),
            if (seller) ...[
              const SizedBox(height: OrdoSpacing.lg),
              OrdoEntrance(order: 4, child: _PhoneRow(phone: phone)),
              const SizedBox(height: OrdoSpacing.lg),
              OrdoEntrance(
                order: 5,
                child: NicknameField(
                  controller: _nickname,
                  name: name,
                  problem: state.nicknameProblem,
                  onChanged: ref
                      .read(onboardingViewModelProvider.notifier)
                      .editNickname,
                ),
              ),
              const SizedBox(height: OrdoSpacing.xs),
              Text(
                l10n.sellerNicknameLater,
                style: OrdoTypography.footnote.copyWith(
                  color: OrdoColors.muted,
                ),
              ),
              const SizedBox(height: OrdoSpacing.lg),
            ],
          ],
          bottom: [
            OrdoButton(
              label: l10n.onboardingNext,
              loading: state.isSaving,
              onPressed: ready ? () => unawaited(_next()) : null,
            ),
          ],
        );
      },
    );
  }
}

/// Телефон продавца: подтверждённый номер входа или просьба добавить его.
class _PhoneRow extends StatelessWidget {
  const new({required this.phone});

  final String? phone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = this.phone;
    return Pressable(
      onPressed: phone == null ? () => showPhoneLinkSheet(context) : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: OrdoSizes.row),
        padding: const EdgeInsets.symmetric(
          horizontal: OrdoSpacing.lg,
          vertical: OrdoSpacing.sm,
        ),
        decoration: const BoxDecoration(
          color: OrdoColors.surface,
          borderRadius: OrdoRadii.mdAll,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.signInPhoneLabel,
                    style: OrdoTypography.caption.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                  Text(
                    phone == null
                        ? l10n.sellerPhoneAdd
                        : PhoneNumber.display(phone),
                    style: OrdoTypography.head.copyWith(
                      color: phone == null ? OrdoColors.primary : null,
                    ),
                  ),
                ],
              ),
            ),
            if (phone == null)
              const Icon(OrdoIcons.chevronRight, color: OrdoColors.chevron)
            else
              Semantics(
                label: l10n.sellerPhoneConfirmed,
                child: const Icon(
                  OrdoIcons.checkCircle,
                  color: OrdoColors.success,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
