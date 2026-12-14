import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/data/auth_providers.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';
import 'package:ordo/features/auth/presentation/auth_error_text.dart';
import 'package:ordo/features/auth/presentation/code_section.dart';
import 'package:ordo/features/auth/presentation/phone_input_formatter.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Вошёл через Telegram или Google: подтвердить свой номер кодом.
///
/// Без кода номер не принимаем: по нему приглашают в магазин и пишут
/// покупатели, чужой вписать нельзя.
Future<void> showPhoneLinkSheet(BuildContext context) => showOrdoSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => const _PhoneLinkSheet(),
);

class _PhoneLinkSheet extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_PhoneLinkSheet> createState() => _PhoneLinkSheetState();
}

class _PhoneLinkSheetState extends ConsumerState<_PhoneLinkSheet> {
  final _phone = TextEditingController();
  final _code = TextEditingController();

  /// Номер, на который ушёл код. `null` — ещё не отправляли.
  PhoneNumber? _sent;
  DateTime? _sentAt;
  String? _demoCode;
  CodeChannel _channel = CodeChannel.sms;
  Failure? _error;
  bool _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    switch (PhoneNumber.parse(_phone.text)) {
      case Err(:final failure):
        setState(() => _error = failure);
      case Ok(value: final phone):
        setState(() {
          _busy = true;
          _error = null;
        });
        final auth = ref.read(authRepositoryProvider);
        final result = await auth.requestPhoneLink(phone);
        final demoCode = result is Ok ? await auth.demoCode(phone) : null;
        if (!mounted) return;
        setState(() {
          _busy = false;
          switch (result) {
            case Ok(:final value):
              _sent = phone;
              _sentAt = DateTime.now();
              _channel = value;
              _demoCode = demoCode;
            case Err(:final failure):
              _error = failure;
          }
        });
    }
  }

  Future<void> _confirm(String code) async {
    final phone = _sent;
    if (phone == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref
        .read(authRepositoryProvider)
        .confirmPhoneLink(phone, code);
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        setState(() {
          _busy = false;
          _error = failure;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = authErrorText(l10n, _error);
    final sent = _sent != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        OrdoSpacing.xl,
        0,
        OrdoSpacing.xl,
        OrdoSpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.phoneLinkTitle, style: OrdoTypography.title1),
          const SizedBox(height: OrdoSpacing.xs),
          Text(
            l10n.phoneLinkAbout,
            style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoTextField(
            label: l10n.signInPhoneLabel,
            hint: l10n.signInPhoneHint,
            prefixText: '+${PhoneNumber.countryCode}',
            controller: _phone,
            errorText: sent ? null : error,
            keyboardType: TextInputType.phone,
            inputFormatters: [NationalPhoneFormatter()],
            enabled: !_busy,
            autofocus: true,
            large: true,
            onChanged: (_) {
              if (sent || _error != null) {
                setState(() {
                  _sent = null;
                  _error = null;
                });
              }
            },
          ),
          if (sent)
            CodeSection(
              controller: _code,
              errorText: error,
              busy: _busy,
              sentAt: _sentAt,
              channel: _channel,
              demoCode: _demoCode,
              onCompleted: (code) => unawaited(_confirm(code)),
              onResend: () {
                _code.clear();
                unawaited(_send());
              },
            ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoButton(
            label: sent ? l10n.phoneLinkConfirm : l10n.phoneLinkSend,
            loading: _busy,
            onPressed: () => unawaited(sent ? _confirm(_code.text) : _send()),
          ),
        ],
      ),
    );
  }
}
