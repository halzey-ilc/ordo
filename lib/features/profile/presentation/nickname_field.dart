import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/profile/data/profile_providers.dart';
import 'package:ordo/features/profile/domain/nickname_ideas.dart';
import 'package:ordo/features/profile/domain/profile.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Поле ника: на лету говорит, свободен ли он, и предлагает свободные.
class NicknameField extends ConsumerStatefulWidget {
  const new({
    required this.controller,
    this.name = '',
    this.problem,
    this.onChanged,
    this.autofocus = false,
    super.key,
  });

  final TextEditingController controller;

  /// Имя человека: из него получаются подсказки.
  final String name;

  /// Ошибка последнего сохранения.
  final NicknameProblem? problem;

  final VoidCallback? onChanged;
  final bool autofocus;

  @override
  ConsumerState<NicknameField> createState() => _NicknameFieldState();
}

class _NicknameFieldState extends ConsumerState<NicknameField> {
  static const _pause = Duration(milliseconds: 350);
  static const _shown = 3;

  Timer? _debounce;

  /// Ответ сервера и для какого ника он пришёл: пока летит новый запрос,
  /// старый ответ к набранному не относится.
  String? _checked;
  bool _free = false;
  List<String> _ideas = const [];

  String get _typed => Nickname.clean(widget.controller.text);

  @override
  void initState() {
    super.initState();
    unawaited(_check());
  }

  @override
  void didUpdateWidget(NicknameField old) {
    super.didUpdateWidget(old);
    if (old.name != widget.name && _typed.isEmpty) _later();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _later() {
    _debounce?.cancel();
    _debounce = Timer(_pause, () => unawaited(_check()));
  }

  Future<void> _check() async {
    final typed = _typed;
    final ideas = nicknameIdeas(name: widget.name, typed: typed);
    final wanted = [if (Nickname.isValid(typed)) typed, ...ideas];
    if (wanted.isEmpty) return;
    final result = await ref
        .read(profileRepositoryProvider)
        .freeNicknames(wanted);
    if (!mounted || typed != _typed) return;
    if (result case Ok(value: final free)) {
      setState(() {
        _checked = typed;
        _free = free.contains(typed);
        _ideas = [
          for (final nick in free)
            if (nick != typed) nick,
        ].take(_shown).toList();
      });
    }
  }

  void _pick(String nick) {
    unawaited(HapticFeedback.selectionClick());
    widget.controller.value = TextEditingValue(
      text: nick,
      selection: TextSelection.collapsed(offset: nick.length),
    );
    setState(() {
      _checked = nick;
      _free = true;
      _ideas = const [];
    });
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final typed = _typed;
    final known = _checked == typed && Nickname.isValid(typed);
    final taken = widget.problem == NicknameProblem.taken || (known && !_free);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OrdoTextField(
          controller: widget.controller,
          label: l10n.nicknameLabel,
          prefixText: '@',
          helperText: known && _free ? l10n.nicknameFree : l10n.nicknameRules,
          errorText: switch (widget.problem) {
            NicknameProblem.invalid => l10n.nicknameRules,
            NicknameProblem.offline => l10n.nicknameOffline,
            _ when taken => l10n.nicknameTaken,
            _ => null,
          },
          autofocus: widget.autofocus,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9_]')),
            LengthLimitingTextInputFormatter(Nickname.maxLength),
          ],
          onChanged: (_) {
            setState(() {});
            _later();
            widget.onChanged?.call();
          },
        ),
        OrdoAnimatedSize(
          alignment: Alignment.topLeft,
          child: _ideas.isEmpty || (known && _free)
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: OrdoSpacing.sm),
                  child: Wrap(
                    spacing: OrdoSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.nicknameIdeas,
                        style: OrdoTypography.footnote.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                      for (final nick in _ideas)
                        OrdoChip(
                          label: '@$nick',
                          selected: false,
                          onSelected: (_) => _pick(nick),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
