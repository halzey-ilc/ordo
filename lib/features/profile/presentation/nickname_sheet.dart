import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/profile/data/profile_providers.dart';
import 'package:ordo/features/profile/domain/profile.dart';
import 'package:ordo/features/profile/presentation/nickname_field.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Выбрать или сменить свой ник.
Future<void> showNicknameSheet(BuildContext context, String? nickname) =>
    showOrdoSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => NicknameSheet(nickname: nickname),
    );

class NicknameSheet extends ConsumerStatefulWidget {
  const new({required this.nickname, super.key});

  final String? nickname;

  @override
  ConsumerState<NicknameSheet> createState() => _NicknameSheetState();
}

class _NicknameSheetState extends ConsumerState<NicknameSheet> {
  late final _text = TextEditingController(text: widget.nickname);
  NicknameProblem? _problem;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final result = await ref
        .read(profileRepositoryProvider)
        .setNickname(_text.text);
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        setState(() {
          _busy = false;
          _problem = failure.reason;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        OrdoSpacing.xl,
        0,
        OrdoSpacing.xl,
        OrdoSpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: ListenableBuilder(
        listenable: _text,
        builder: (context, _) {
          final clean = Nickname.clean(_text.text);
          final had = widget.nickname;
          // Стереть ник целиком — тоже сохранение.
          final ready =
              clean != (had ?? '') &&
              (clean.isEmpty ? had != null : Nickname.isValid(clean));
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.nicknameTitle, style: OrdoTypography.title1),
              const SizedBox(height: OrdoSpacing.xs),
              Text(
                l10n.nicknameAbout,
                style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
              ),
              const SizedBox(height: OrdoSpacing.lg),
              NicknameField(
                controller: _text,
                name: ref.watch(myProfileProvider).value?.name ?? '',
                problem: _problem,
                autofocus: true,
                onChanged: () {
                  if (_problem != null) setState(() => _problem = null);
                },
              ),
              const SizedBox(height: OrdoSpacing.lg),
              OrdoButton(
                label: clean.isEmpty && had != null
                    ? l10n.nicknameRemove
                    : l10n.commonSave,
                loading: _busy,
                onPressed: ready && !_busy ? _save : null,
              ),
            ],
          );
        },
      ),
    );
  }
}
