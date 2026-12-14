import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/photos/photos.dart';

/// Что набрали после «@» прямо перед курсором; `null` — никого не зовут.
({int start, String query})? mentionQuery(TextEditingValue value) {
  final cursor = value.selection.baseOffset;
  if (cursor < 1 || !value.selection.isCollapsed) return null;
  final match = RegExp(r'(?:^|\s)@([^\s@]{0,24})$')
      .firstMatch(value.text.substring(0, cursor));
  if (match == null) return null;
  final query = match[1]!;
  return (start: cursor - query.length - 1, query: query.toLowerCase());
}

/// Кого предложить: имя или ник начинается с набранного.
List<ChatPerson> mentionMatches(List<ChatPerson> people, String query) => [
  for (final p in people)
    if (!p.me &&
        p.name != null &&
        (p.name!.toLowerCase().split(' ').any((w) => w.startsWith(query)) ||
            (p.nickname?.startsWith(query) ?? false)))
      p,
];

/// Люди группы над полем ввода, пока набирают «@».
class MentionSuggestions extends StatelessWidget {
  const new({
    required this.controller,
    required this.people,
    required this.palette,
    required this.onPicked,
    super.key,
  });

  final TextEditingController controller;
  final List<ChatPerson> people;
  final ChatPalette palette;
  final ValueChanged<ChatMention> onPicked;

  void _pick(ChatPerson person, int start) {
    final name = person.name!;
    final cursor = controller.selection.baseOffset;
    final text = controller.text.replaceRange(start, cursor, '@$name ');
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: start + name.length + 2),
    );
    onPicked(ChatMention(userId: person.userId, name: name));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final query = mentionQuery(controller.value);
      final found = query == null
          ? const <ChatPerson>[]
          : mentionMatches(people, query.query);
      return OrdoAnimatedSize(
        duration: OrdoMotion.fast,
        alignment: Alignment.bottomCenter,
        child: found.isEmpty
            ? const SizedBox(width: double.infinity)
            : ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 208),
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: OrdoSpacing.xs),
                  itemCount: found.length,
                  itemBuilder: (_, i) {
                    final person = found[i];
                    return InkWell(
                      borderRadius: OrdoRadii.mdAll,
                      onTap: () => _pick(person, query!.start),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: OrdoSpacing.sm,
                          vertical: OrdoSpacing.xs + 2,
                        ),
                        child: Row(
                          children: [
                            PersonAvatar(
                              person.name!,
                              path: person.avatarPath,
                              size: 36,
                            ),
                            const SizedBox(width: OrdoSpacing.md),
                            Expanded(
                              child: Text(
                                person.name!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OrdoTypography.label.copyWith(
                                  color: palette.text,
                                ),
                              ),
                            ),
                            if (person.nickname case final nick?)
                              Text(
                                '@$nick',
                                style: OrdoTypography.footnote.copyWith(
                                  color: palette.dim,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
      );
    },
  );
}
