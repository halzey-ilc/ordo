import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/broadcast_sheet.dart';
import 'package:ordo/features/chat/presentation/chat_screen.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/contact_list.dart';
import 'package:ordo/features/chat/presentation/floor_setup.dart';
import 'package:ordo/features/chat/presentation/group_form_screen.dart';
import 'package:ordo/features/chat/presentation/incognito_widgets.dart';
import 'package:ordo/features/chat/presentation/phone_lookup.dart';
import 'package:ordo/features/chat/presentation/pick_people_screen.dart';
import 'package:ordo/features/team/team.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Создаёт личный чат и открывает его вместо шагов «нового чата».
Future<void> startDirectChat(
  BuildContext context,
  WidgetRef ref,
  ChatContact contact, {
  Duration? ttl,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await ref
      .read(chatRepositoryProvider)
      .create(memberIds: [contact.userId], ttl: ttl);
  if (!context.mounted) return;
  switch (result) {
    case Ok(:final value):
      finishNewChat(
        context,
        ChatScreen(
          chatId: value,
          fallbackTitle: contact.name ?? l10n.chatNoName,
        ),
      );
    case Err(:final failure):
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(chatErrorText(l10n, failure))));
  }
}

/// Новый чат (F-23), первый шаг: что создаём или кому пишем. Группа,
/// инкогнито и этаж — каждый на своих следующих экранах.
class NewChatScreen extends ConsumerStatefulWidget {
  const new({super.key});

  /// Открывает поверх вкладок, снизу вверх.
  static Future<void> open(BuildContext context) =>
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          settings: const RouteSettings(name: newChatRoute),
          builder: (_) => const NewChatScreen(),
        ),
      );

  @override
  ConsumerState<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends ConsumerState<NewChatScreen> {
  String _query = '';
  bool _busy = false;

  /// Второе касание, пока сервер отвечает, создало бы второй чат.
  Future<void> _direct(
    BuildContext context,
    ChatContact c, {
    Duration? ttl,
  }) async {
    if (_busy) return;
    _busy = true;
    try {
      await startDirectChat(context, ref, c, ttl: ttl);
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final membership = ref.watch(myMembershipProvider).value;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: l10n.chatCancel,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(OrdoIcons.close),
        ),
        title: Text(l10n.chatNew),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
            child: OrdoSearchField(
              hint: l10n.newChatSearch,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          const SizedBox(height: OrdoSpacing.md),
          // Ищут человека — действия не мешают.
          OrdoAnimatedSize(
            alignment: Alignment.topCenter,
            child: _query.trim().isNotEmpty
                ? const SizedBox(width: double.infinity)
                : OrdoGroup(
                    children: [
                      _Action(
                        icon: OrdoIcons.groupsOutlined,
                        color: OrdoColors.avatars[0],
                        title: l10n.newChatGroup,
                        hint: l10n.newChatGroupHint,
                        onTap: () => pushNewChatStep(
                          context,
                          PickPeopleScreen.many(
                            onDone: (context, people) => pushNewChatStep(
                              context,
                              GroupFormScreen.create(people: people),
                            ),
                          ),
                        ),
                      ),
                      // Группа этажа — для продавцов.
                      if (membership != null)
                        _Action(
                          icon: OrdoIcons.storefrontOutlined,
                          color: OrdoColors.avatars[2],
                          title: l10n.chatFloor,
                          hint: l10n.newChatFloorHint,
                          onTap: () => pushNewChatStep(
                            context,
                            const FloorSetupScreen(),
                          ),
                        ),
                      _Action(
                        icon: OrdoIcons.groupAddOutlined,
                        color: OrdoColors.avatars[1],
                        title: l10n.floorJoinTab,
                        hint: l10n.joinCodeHint,
                        onTap: () => pushNewChatStep(
                          context,
                          const FloorSetupScreen(onlyJoin: true),
                        ),
                      ),
                      _Action(
                        icon: OrdoIcons.darkMode,
                        color: ChatPalette.moon.mine,
                        iconColor: ChatPalette.moon.action,
                        title: l10n.chatIncognito,
                        hint: l10n.chatIncognitoHint,
                        onTap: () => pushNewChatStep(
                          context,
                          PickPeopleScreen.one(
                            title: l10n.pickPeopleOne,
                            hint: l10n.incognitoPickHint,
                            onPicked: (context, c) =>
                                _direct(context, c, ttl: incognitoTtls.first),
                          ),
                        ),
                      ),
                      // Рассылка и приглашение — дело владельца и
                      // администратора.
                      if (membership != null && membership.role.isManager) ...[
                        _Action(
                          icon: OrdoIcons.campaignOutlined,
                          color: OrdoColors.accent,
                          iconColor: OrdoColors.graphite,
                          title: l10n.chatBroadcast,
                          hint: l10n.chatBroadcastHint,
                          onTap: () =>
                              showBroadcastSheet(context, membership.orgId),
                        ),
                        _Action(
                          icon: OrdoIcons.personAddAltOutlined,
                          color: OrdoColors.avatars[3],
                          title: l10n.chatInvite,
                          hint: l10n.chatInviteHint,
                          onTap: () => showInviteSheet(
                            context,
                            orgId: membership.orgId,
                            myRole: membership.role,
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
          PhoneLookup(query: _query, onTap: (c) => _direct(context, c)),
          OrdoSectionHeader(
            membership == null ? l10n.chatPeople : l10n.chatMyTeam,
          ),
          ContactList(query: _query, onTap: (c) => _direct(context, c)),
        ],
      ),
    );
  }
}

/// Что создать: цветной круг, название и для чего это.
class _Action extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    required this.title,
    required this.hint,
    required this.onTap,
    this.iconColor = OrdoColors.onGraphite,
  });

  final IconData icon;
  final Color color;
  final Color iconColor;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OrdoRow(
    leading: Container(
      width: OrdoSizes.compactControl,
      height: OrdoSizes.compactControl,
      decoration: BoxDecoration(
        gradient: OrdoGradients.avatar(color),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 22, color: iconColor),
    ),
    title: title,
    subtitle: hint,
    onTap: onTap,
  );
}
