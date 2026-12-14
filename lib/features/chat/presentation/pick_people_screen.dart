import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/contact_list.dart';
import 'package:ordo/features/chat/presentation/phone_lookup.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Выбор коллег: нескольких для группы или одного для инкогнито.
class PickPeopleScreen extends StatefulWidget {
  const new many({
    required this.onDone,
    this.exclude = const {},
    this.action,
    super.key,
  }) : onPicked = null,
       title = null,
       hint = null;

  const new one({
    required this.onPicked,
    required this.title,
    this.hint,
    super.key,
  }) : onDone = null,
       exclude = const {},
       action = null;

  final void Function(BuildContext context, List<ChatContact> people)? onDone;
  final void Function(BuildContext context, ChatContact person)? onPicked;

  /// Уже в группе.
  final Set<String> exclude;
  final String? title;
  final String? hint;

  /// Подпись кнопки; по умолчанию «Далее».
  final String? action;

  @override
  State<PickPeopleScreen> createState() => _PickPeopleScreenState();
}

class _PickPeopleScreenState extends State<PickPeopleScreen> {
  final _picked = <ChatContact>[];
  final _strip = ScrollController();
  String _query = '';

  @override
  void dispose() {
    _strip.dispose();
    super.dispose();
  }

  void _toggle(ChatContact c) {
    final had = _picked.any((p) => p.userId == c.userId);
    unawaited(HapticFeedback.selectionClick());
    setState(
      () => had
          ? _picked.removeWhere((p) => p.userId == c.userId)
          : _picked.add(c),
    );
    if (had) return;
    // Новый человек виден в полоске выбранных.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_strip.hasClients) return;
      _strip.animateTo(
        _strip.position.maxScrollExtent,
        duration: OrdoMotion.base,
        curve: OrdoMotion.curve,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final many = widget.onDone != null;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? l10n.pickPeopleTitle)),
      bottomNavigationBar: !many
          ? null
          : OrdoBottomAction(
              child: OrdoButton(
                label: _picked.isEmpty
                    ? widget.action ?? l10n.pickPeopleNext
                    : '${widget.action ?? l10n.pickPeopleNext}'
                          ' · ${_picked.length}',
                onPressed: _picked.isEmpty
                    ? null
                    : () => widget.onDone!(context, [..._picked]),
              ),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
            child: OrdoSearchField(
              hint: l10n.newChatSearch,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          OrdoAnimatedSize(
            alignment: Alignment.topCenter,
            child: _picked.isEmpty
                ? const SizedBox(width: double.infinity)
                : SizedBox(
                    height: 96,
                    child: ListView.builder(
                      controller: _strip,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(
                        OrdoSpacing.screen,
                        OrdoSpacing.md,
                        OrdoSpacing.screen,
                        0,
                      ),
                      itemCount: _picked.length,
                      itemBuilder: (_, i) => _PickedPerson(
                        key: ValueKey(_picked[i].userId),
                        contact: _picked[i],
                        onRemove: () => _toggle(_picked[i]),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: OrdoSpacing.md),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.only(bottom: OrdoSpacing.lg),
              children: [
                if (widget.hint case final hint?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      OrdoSpacing.xxl,
                      0,
                      OrdoSpacing.xxl,
                      OrdoSpacing.md,
                    ),
                    child: Text(
                      hint,
                      style: OrdoTypography.footnote.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                  ),
                PhoneLookup(
                  query: _query,
                  picked: many ? {for (final p in _picked) p.userId} : null,
                  onTap: many ? _toggle : (c) => widget.onPicked!(context, c),
                ),
                ContactList(
                  query: _query,
                  exclude: widget.exclude,
                  picked: many ? {for (final p in _picked) p.userId} : null,
                  onTap: many ? _toggle : (c) => widget.onPicked!(context, c),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Выбранный в полоске сверху: касание убирает.
class _PickedPerson extends StatelessWidget {
  const new({required this.contact, required this.onRemove, super.key});

  final ChatContact contact;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = contact.name ?? l10n.chatNoName;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: OrdoMotion.of(context, OrdoMotion.fast),
      curve: Curves.easeOutBack,
      builder: (_, value, child) => Transform.scale(scale: value, child: child),
      child: Pressable(
        semanticLabel: l10n.pickPeopleRemove(name),
        onPressed: onRemove,
        child: SizedBox(
          width: 68,
          child: ExcludeSemantics(
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    PersonAvatar(name, path: contact.avatarPath, size: 52),
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: OrdoColors.offline,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: OrdoColors.background,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          OrdoIcons.close,
                          size: 10,
                          color: OrdoColors.onGraphite,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: OrdoSpacing.xs),
                Text(
                  name.split(' ').first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrdoTypography.caption,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
