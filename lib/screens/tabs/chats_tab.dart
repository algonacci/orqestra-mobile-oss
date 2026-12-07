import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../constants/app_constants.dart';
import '../../state/models.dart';
import '../../state/store.dart';
import '../../theme/tokens.dart';
import '../../utils/format.dart';
import '../../widgets/adaptive.dart';
import '../../widgets/layout.dart';
import '../chat_screen.dart';

class ChatRoute extends StatelessWidget {
  const ChatRoute({required this.uid, super.key});
  final String uid;

  @override
  Widget build(BuildContext context) =>
      twoPaneOf(context) ? ChatsTab(selected: uid) : ChatScreen(key: ValueKey(uid), uid: uid);
}

class ChatsTab extends StatelessWidget {
  const ChatsTab({this.selected, super.key});

  final String? selected;

  @override
  Widget build(BuildContext context) {
    if (!twoPaneOf(context)) return _list(context);
    final l10n = AppLocalizations.of(context)!;
    final store = context.watch<AppStore>();
    final uid = selected;
    final open = uid != null && store.chat(uid) != null && !store.chat(uid)!.deleted;
    return TwoPane(
      list: _list(context),
      detail: open ? ChatScreen(key: ValueKey(uid), uid: uid, embedded: true) : PaneEmpty(l10n.chatPaneEmpty),
    );
  }

  Widget _list(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = context.watch<AppStore>();
    final t = Tok.of(context);
    final chats = store.chats;
    bool busy(ChatSummary c) => c.running || store.leased.contains(c.uid);
    // Working sessions on top, as on the desktop; each part newest first.
    final running = chats.where(busy).toList();
    final rest = chats.where((c) => !busy(c)).toList();
    Widget tile(ChatSummary c) => Tile(
          leading: busy(c)
              ? const Spinner(size: 16)
              : Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: t.attention, border: Border.all(color: t.border)),
                  child: Text(c.agent.isEmpty ? '·' : c.agent.substring(0, 1).toUpperCase(),
                      style: TextStyle(fontFamily: monoFamily(context), fontSize: 12, fontWeight: FontWeight.w700, color: t.accent)),
                ),
          title: c.title.isNotEmpty ? c.title : (c.loaded ? l10n.untitledChat : '…'),
          subtitle: [
            if (c.dir.isNotEmpty) folderName(c.dir),
            if (c.last.isNotEmpty) c.last.replaceAll('\n', ' '),
          ].join(' · '),
          info: ago(context, c.updatedMs),
          selected: c.uid == selected,
          onTap: () => context.go(chatPath(c.uid)),
        );

    return AdaptivePage(
      title: l10n.navChats,
      showBack: false,
      onRefresh: store.sync,
      actions: [
        BarIcon(
          ios: CupertinoIcons.plus_bubble,
          material: Icons.add_comment_outlined,
          tooltip: l10n.newChat,
          onPressed: () => context.push(AppRoutes.newChat),
        ),
      ],
      slivers: [
        if (running.isNotEmpty)
          SliverToBoxAdapter(child: Section(label: l10n.sectionRuns, children: [for (final c in running) tile(c)])),
        SliverToBoxAdapter(
          child: Section(
            label: running.isEmpty ? null : l10n.sectionChats,
            children: chats.isEmpty ? [EmptyNote(l10n.emptyChats)] : [for (final c in rest) tile(c)],
          ),
        ),
      ],
    );
  }
}
