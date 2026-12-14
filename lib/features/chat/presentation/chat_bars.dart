import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Закреплённое сообщение под шапкой. Касание ведёт к нему.
class ChatPinnedBar extends StatelessWidget {
  const new({
    required this.text,
    required this.palette,
    required this.onTap,
    this.onUnpin,
    super.key,
  });

  final String text;
  final ChatPalette palette;
  final VoidCallback onTap;

  /// `null` — открепить нельзя: не администратор.
  final VoidCallback? onUnpin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: palette.bar,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: OrdoSizes.control),
          padding: const EdgeInsets.only(left: OrdoSpacing.lg),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.line)),
          ),
          child: Row(
            children: [
              Icon(OrdoIcons.pushPinOutlined, size: 20, color: palette.action),
              const SizedBox(width: OrdoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.chatPinned,
                      style: OrdoTypography.footnote.copyWith(
                        color: palette.action,
                        fontWeight: OrdoTypography.semibold,
                      ),
                    ),
                    Text(
                      text.replaceAll(RegExp(r'\s+'), ' '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrdoTypography.subhead.copyWith(
                        color: palette.text,
                      ),
                    ),
                  ],
                ),
              ),
              if (onUnpin != null)
                IconButton(
                  tooltip: l10n.chatUnpinMessage,
                  onPressed: onUnpin,
                  icon: Icon(OrdoIcons.close, size: 18, color: palette.dim),
                )
              else
                const SizedBox(width: OrdoSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

/// Поиск по переписке вместо шапки: строка, счёт и стрелки по найденному.
class ChatSearchBar extends ConsumerStatefulWidget {
  const new({
    required this.chatId,
    required this.palette,
    required this.onShow,
    required this.onClose,
    super.key,
  });

  final String chatId;
  final ChatPalette palette;

  /// Показать найденное сообщение.
  final ValueChanged<String> onShow;
  final VoidCallback onClose;

  @override
  ConsumerState<ChatSearchBar> createState() => _ChatSearchBarState();
}

class _ChatSearchBarState extends ConsumerState<ChatSearchBar> {
  static const _pause = Duration(milliseconds: 250);

  Timer? _timer;
  List<String>? _found;
  int _at = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _changed(String query) {
    _timer?.cancel();
    if (query.trim().length < 2) {
      setState(() => _found = null);
      return;
    }
    _timer = Timer(_pause, () async {
      final found = await ref
          .read(chatRepositoryProvider)
          .search(widget.chatId, query);
      if (!mounted) return;
      setState(() {
        _found = found;
        _at = 0;
      });
      if (found.isNotEmpty) widget.onShow(found.first);
    });
  }

  void _move(int step) {
    setState(() => _at += step);
    widget.onShow(_found![_at]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = widget.palette;
    final found = _found;
    final count = found?.length ?? 0;
    return Container(
      height: 59,
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xs),
      decoration: BoxDecoration(
        color: palette.bar,
        border: Border(bottom: BorderSide(color: palette.line)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.chatCancel,
            onPressed: widget.onClose,
            icon: Icon(OrdoIcons.close, color: palette.action),
          ),
          Expanded(
            child: TextField(
              autofocus: true,
              onChanged: _changed,
              textInputAction: TextInputAction.search,
              cursorColor: palette.action,
              style: OrdoTypography.body.copyWith(color: palette.text),
              decoration: InputDecoration(
                hintText: l10n.chatFindHint,
                hintStyle: OrdoTypography.body.copyWith(color: palette.dim),
                filled: false,
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          if (found != null)
            Text(
              count == 0 ? l10n.chatFindNone : '${_at + 1}/$count',
              style: OrdoTypography.footnote.copyWith(color: palette.dim),
            ),
          // Вверх — к более старым, как они и лежат в переписке.
          IconButton(
            tooltip: l10n.chatFindOlder,
            onPressed: _at + 1 < count ? () => _move(1) : null,
            icon: Icon(
              OrdoIcons.expandLess,
              color: _at + 1 < count ? palette.action : palette.line,
            ),
          ),
          IconButton(
            tooltip: l10n.chatFindNewer,
            onPressed: _at > 0 && count > 0 ? () => _move(-1) : null,
            icon: Icon(
              OrdoIcons.expandMore,
              color: _at > 0 && count > 0 ? palette.action : palette.line,
            ),
          ),
        ],
      ),
    );
  }
}
