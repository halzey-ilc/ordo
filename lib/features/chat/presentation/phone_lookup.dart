import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/contact_list.dart';
import 'package:ordo/features/profile/profile.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Полный номер из строки поиска или `null`: имя и недобранный номер не
/// ищем. Девять цифр с нуля — это «0555…» без последней.
PhoneNumber? phoneInQuery(String query) {
  if (query.trim().startsWith('0') &&
      query.replaceAll(RegExp(r'\D'), '').length < 10) {
    return null;
  }
  return switch (PhoneNumber.parse(query)) {
    Ok(:final value) => value,
    Err() => null,
  };
}

/// Начало ника из строки поиска: латиница с «@» или без. `null` — это имя
/// или слишком коротко, чтобы спрашивать сервер.
String? nicknameInQuery(String query) {
  return Nickname.isValid(query) ? Nickname.clean(query) : null;
}

/// Люди не из списка коллег: набрали полный номер или ник — под строкой
/// поиска появляются найденные.
class PhoneLookup extends ConsumerStatefulWidget {
  const new({required this.query, required this.onTap, this.picked, super.key});

  final String query;
  final ValueChanged<ChatContact> onTap;

  /// Отмеченные id; `null` — выбирают одного.
  final Set<String>? picked;

  @override
  ConsumerState<PhoneLookup> createState() => _PhoneLookupState();
}

class _PhoneLookupState extends ConsumerState<PhoneLookup> {
  /// Число поисков в час ограничено: ждём, пока номер допишут.
  static const _pause = Duration(milliseconds: 450);

  Timer? _timer;
  PhoneNumber? _phone;
  String? _nickname;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(PhoneLookup old) {
    super.didUpdateWidget(old);
    if (old.query != widget.query) _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    final phone = phoneInQuery(widget.query);
    final nickname = phone == null ? nicknameInQuery(widget.query) : null;
    if (phone == _phone && nickname == _nickname) return;
    _phone = null;
    _nickname = null;
    if (phone == null && nickname == null) return;
    _timer = Timer(
      _pause,
      () => setState(() {
        _phone = phone;
        _nickname = nickname;
      }),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final found = switch ((_phone, _nickname)) {
      (final phone?, _) => switch (ref.watch(chatPersonProvider(phone.e164))) {
        AsyncData(:final value?) => _people([value], phone.formatted),
        AsyncError(:final error) => _Note(chatErrorText(l10n, error)),
        AsyncData() => _Note(l10n.chatPhoneNotFound(phone.formatted)),
        _ => _Note(l10n.chatPhoneSearching(phone.formatted)),
      },
      (_, final nickname?) => switch (ref.watch(
        chatNicknamesProvider(nickname),
      )) {
        AsyncData(:final value) when value.isNotEmpty => _people(value, null),
        AsyncError(:final error) => _Note(chatErrorText(l10n, error)),
        AsyncData() => _Note(l10n.chatPhoneNotFound('@$nickname')),
        _ => _Note(l10n.chatPhoneSearching('@$nickname')),
      },
      _ => null,
    };
    return OrdoAnimatedSize(
      alignment: Alignment.topCenter,
      child: found == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: OrdoSpacing.md),
              child: found,
            ),
    );
  }

  /// [status] — номер, по которому нашли; ник строка покажет сама.
  Widget _people(List<ChatContact> people, String? status) => OrdoGroup(
    children: [
      for (final person in people)
        ContactRow(
          contact: person,
          status: status,
          online: false,
          picked: widget.picked?.contains(person.userId),
          onTap: () => widget.onTap(person),
        ),
    ],
  );
}

class _Note extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: OrdoSpacing.xl,
      vertical: OrdoSpacing.sm,
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
    ),
  );
}
