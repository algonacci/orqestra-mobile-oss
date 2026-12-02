import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';

import '../../constants/app_constants.dart';
import '../../state/store.dart';
import '../../theme/tokens.dart';
import '../../utils/format.dart';
import '../../widgets/adaptive.dart';

class ChatsTab extends StatelessWidget {
  const ChatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = context.watch<AppStore>();
    final t = Tok.of(context);
    final chats = store.chats;

    return AdaptivePage(
      title: l10n.navChats,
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
        SliverToBoxAdapter(
          child: Section(
            children: chats.isEmpty
                ? [EmptyNote(l10n.emptyChats)]
                : [
                    for (final c in chats)
                      Tile(
                        leading: (c.running || store.leased.contains(c.uid))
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
                        onTap: () => context.push('${AppRoutes.chat}/${c.uid}'),
                      ),
                  ],
          ),
        ),
      ],
    );
  }
}
