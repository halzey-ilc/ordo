import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/auth/presentation/code_cells.dart';
import 'package:ordo/features/auth/presentation/sign_in_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Клетки кода и строка «Код вставится сам» / «Ещё раз через 0:42».
class CodeSection extends StatelessWidget {
  const new({
    required this.controller,
    required this.errorText,
    required this.busy,
    required this.sentAt,
    required this.channel,
    required this.onCompleted,
    required this.onResend,
    this.demoCode,
    super.key,
  });

  final TextEditingController controller;
  final String? errorText;
  final bool busy;
  final DateTime? sentAt;
  final CodeChannel channel;
  final ValueChanged<String> onCompleted;
  final VoidCallback onResend;

  /// Демо-сборка: код на виду, касание вставляет его и входит.
  final String? demoCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = OrdoTypography.footnote.copyWith(color: OrdoColors.muted);
    return Padding(
      padding: const EdgeInsets.only(top: OrdoSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            channel == CodeChannel.whatsapp && demoCode == null
                ? l10n.signInCodeWhatsapp
                : l10n.signInCodeLabel,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          if (demoCode case final code?) ...[
            _DemoCode(
              code: code,
              onPressed: busy
                  ? null
                  : () {
                      controller.text = code;
                      onCompleted(code);
                    },
            ),
            const SizedBox(height: OrdoSpacing.md),
          ],
          CodeCells(
            controller: controller,
            length: SignInViewModel.codeLength,
            semanticLabel: l10n.signInCodeLabel,
            hasError: errorText != null,
            enabled: !busy,
            onCompleted: onCompleted,
          ),
          const SizedBox(height: OrdoSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  errorText ??
                      (demoCode != null
                          ? l10n.signInDemoHint
                          : channel == CodeChannel.whatsapp
                          ? l10n.signInCodeFromWhatsapp
                          : l10n.signInCodeAutofill),
                  style: errorText == null
                      ? muted
                      : muted.copyWith(color: OrdoColors.danger),
                ),
              ),
              _ResendTimer(sentAt: sentAt, onResend: busy ? null : onResend),
            ],
          ),
        ],
      ),
    );
  }
}

/// Плашка с демо-кодом.
class _DemoCode extends StatelessWidget {
  const new({required this.code, required this.onPressed});

  final String code;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Pressable(
      semanticLabel: '${l10n.signInDemoCode} $code',
      onPressed: onPressed,
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(
            minHeight: OrdoSizes.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: OrdoSpacing.lg,
            vertical: OrdoSpacing.md,
          ),
          decoration: const BoxDecoration(
            color: OrdoColors.primaryContainer,
            borderRadius: OrdoRadii.lgAll,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.signInDemoCode,
                  style: OrdoTypography.subhead.copyWith(
                    color: OrdoColors.primary,
                  ),
                ),
              ),
              Text(
                '${code.substring(0, code.length ~/ 2)} '
                '${code.substring(code.length ~/ 2)}',
                style: OrdoTypography.title2.copyWith(
                  color: OrdoColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Обратный отсчёт до повторной отправки, затем ссылка «Отправить ещё раз».
class _ResendTimer extends StatefulWidget {
  const new({required this.sentAt, required this.onResend});

  final DateTime? sentAt;
  final VoidCallback? onResend;

  @override
  State<_ResendTimer> createState() => _ResendTimerState();
}

class _ResendTimerState extends State<_ResendTimer> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left == Duration.zero) _ticker?.cancel();
      setState(() {});
    });
  }

  @override
  void didUpdateWidget(_ResendTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sentAt != widget.sentAt) _start();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Duration get _left {
    final sentAt = widget.sentAt;
    if (sentAt == null) return Duration.zero;
    final left =
        SignInViewModel.resendDelay - DateTime.now().difference(sentAt);
    return left.isNegative ? Duration.zero : left;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final left = _left;
    if (left > Duration.zero) {
      final seconds = left.inSeconds.remainder(60).toString().padLeft(2, '0');
      return Text(
        l10n.signInResendIn('${left.inMinutes}:$seconds'),
        style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
      );
    }
    return TextButton(
      onPressed: widget.onResend,
      child: Text(l10n.signInResend),
    );
  }
}
