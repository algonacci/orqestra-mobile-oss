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
import '../../utils/toast_helper.dart';
import '../../widgets/adaptive.dart';
import '../../widgets/approval_card.dart';
import '../../widgets/capture_sheet.dart';
import '../../widgets/layout.dart';
import '../../widgets/md.dart';

String _kindLabel(AppLocalizations l10n, Rec item) => switch (item.s('kind')) {
      'run_done' => l10n.inboxRunDone,
      'run_failed' => l10n.inboxRunFailed,
      'capture' || 'capture_review' => l10n.inboxCapture,
      'note' => l10n.inboxNote,
      'summary' => l10n.inboxSummary,
      _ => item.s('kind'),
    };

/// On a wide screen an item opens in a pane beside the list instead of a sheet.
class InboxTab extends StatefulWidget {
  const InboxTab({super.key});

  @override
  State<InboxTab> createState() => _InboxTabState();
}

class _InboxTabState extends State<InboxTab> {
  String? _selected;

  void _open(Rec item) {
    final l10n = AppLocalizations.of(context)!;
    context.read<AppStore>().markRead(item);
    if (twoPaneOf(context)) {
      setState(() => _selected = item.id);
    } else {
      showSheet(context, (c) => _InboxDetail(item: item, kind: _kindLabel(l10n, item)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!twoPaneOf(context)) return _list(context);
    final l10n = AppLocalizations.of(context)!;
    final store = context.watch<AppStore>();
    final item = store.openInbox.where((e) => e.id == _selected).firstOrNull;
    return TwoPane(
      list: _list(context),
      detail: item == null
          ? PaneEmpty(l10n.inboxPaneEmpty)
          : ColoredBox(
              color: Tok.of(context).bg,
              child: SafeArea(
                left: false,
                child: SingleChildScrollView(
                  key: ValueKey(item.id),
                  child: _InboxDetail(item: item, kind: _kindLabel(l10n, item), onClose: () => setState(() => _selected = null)),
                ),
              ),
            ),
    );
  }

  Widget _list(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = context.watch<AppStore>();
    final items = store.openInbox;

    return AdaptivePage(
      title: l10n.navInbox,
      onRefresh: store.sync,
      actions: [
        BarIcon(ios: CupertinoIcons.square_pencil, material: Icons.edit_note, tooltip: l10n.captureTitle, onPressed: () => showCaptureSheet(context)),
      ],
      slivers: [
        if (store.approvals.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(children: [for (final a in store.approvals) ApprovalCard(approval: a)]),
            ),
          ),
        SliverToBoxAdapter(
          child: Section(
            footer: items.isEmpty ? null : l10n.inboxSwipeHint,
            children: items.isEmpty ? [EmptyNote(l10n.emptyInbox)] : [for (final it in items) _InboxRow(item: it, selected: it.id == _selected, onOpen: () => _open(it))],
          ),
        ),
      ],
    );
  }
}

class _InboxRow extends StatelessWidget {
  const _InboxRow({required this.item, required this.selected, required this.onOpen});
  final Rec item;
  final bool selected;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final store = context.read<AppStore>();
    final unread = item.i('read_at') == 0;
    final failed = item.s('kind') == 'run_failed';

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: t.accent,
        child: Text(l10n.inboxResolve, style: TextStyle(color: t.onAccent, fontWeight: FontWeight.w600)),
      ),
      onDismissed: (_) {
        store.resolve(item);
        ToastHelper.show(context, title: l10n.inboxResolved);
      },
      child: Tile(
        leading: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: failed ? t.danger : (unread ? t.accent : Colors.transparent)),
        ),
        title: item.s('title'),
        titleStyle: TextStyle(fontWeight: unread ? FontWeight.w600 : FontWeight.w400),
        subtitle: '${_kindLabel(l10n, item)} · ${ago(context, item.i('created_at'))}',
        selected: selected,
        onTap: onOpen,
      ),
    );
  }
}

class _InboxDetail extends StatelessWidget {
  const _InboxDetail({required this.item, required this.kind, this.onClose});
  final Rec item;
  final String kind;
  /// Set when shown in a pane; a sheet closes itself instead.
  final VoidCallback? onClose;

  void _close(BuildContext context) => onClose == null ? Navigator.pop(context) : onClose!();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final store = context.read<AppStore>();
    final session = item.s('session_id');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(kind.toUpperCase(),
            style: TextStyle(fontFamily: monoFamily(context), fontSize: 11, letterSpacing: 1.1, color: t.muted, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(item.s('title'), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: t.text)),
        if (item.s('body').isNotEmpty) ...[
          const SizedBox(height: 10),
          if (onClose != null)
            Md(item.s('body'), fontSize: 14)
          else
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .45),
              child: SingleChildScrollView(child: Md(item.s('body'), fontSize: 14)),
            ),
        ],
        const SizedBox(height: 12),
        Row(children: [
          if (session.isNotEmpty && store.chat(session) != null)
            TextAction(
              label: l10n.openChat,
              onPressed: () {
                if (onClose == null) Navigator.pop(context);
                context.go(chatPath(session));
              },
            ),
          const Spacer(),
          PrimaryButton(
            label: l10n.inboxResolve,
            onPressed: () {
              store.resolve(item);
              _close(context);
            },
          ),
        ]),
      ]),
    );
  }
}
