import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';

import '../state/models.dart';
import '../state/store.dart';
import '../theme/tokens.dart';
import '../utils/format.dart';
import '../utils/toast_helper.dart';
import '../widgets/adaptive.dart';
import '../widgets/approval_card.dart';
import '../widgets/md.dart';
import 'tabs/home_tab.dart' show jobStateLabel;

/// A synced chat, read from its body, with a composer that hands the message
/// to the desktop that last ran the chat.
class ChatScreen extends StatefulWidget {
  const ChatScreen({required this.uid, this.embedded = false, super.key});

  final String uid;
  /// Shown as the right pane beside the chat list: no back button.
  final bool embedded;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final AppStore _store = context.read<AppStore>();
  late final _text = TextEditingController(text: _store.drafts[widget.uid])..addListener(_keepDraft);
  Map<String, dynamic>? _body;
  bool _loading = true;
  bool _failed = false;
  bool _showTools = false;
  Timer? _timer;
  int _shownUpdated = -1;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _refresh());
  }

  void _keepDraft() {
    if (!_store.session.signedIn || _text.text.isEmpty) {
      _store.drafts.remove(widget.uid);
    } else {
      _store.drafts[widget.uid] = _text.text;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final store = context.read<AppStore>();
    await store.sync();
    final s = store.chat(widget.uid);
    if (s != null && s.updatedMs != _shownUpdated) await _load();
  }

  Future<void> _load() async {
    final store = context.read<AppStore>();
    try {
      final b = await store.loadChat(widget.uid);
      if (!mounted) return;
      setState(() {
        _body = b;
        _failed = false;
        _shownUpdated = store.chat(widget.uid)?.updatedMs ?? 0;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context)!;
    final text = _text.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.selectionClick();
    _text.clear();
    await context.read<AppStore>().sendMessage(widget.uid, text);
    if (mounted) ToastHelper.show(context, title: l10n.messageQueued);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final ios = isIOS(context);
    final store = context.watch<AppStore>();
    final summary = store.chat(widget.uid);
    final body = _body;
    final msgs = body == null ? const <ChatMessage>[] : ChatMessage.listFrom(body);
    final shown = msgs.where((m) => _showTools || m.role != ChatRole.tool).toList();
    final jobs = store.jobsFor(widget.uid).where((j) => j.state != 'done').toList();
    final approvals = store.approvals.where((a) => a.chatUid == widget.uid).toList();
    final busy = (summary?.running ?? false) || store.leased.contains(widget.uid);
    final deleted = body?['deleted'] == true;

    final title = summary?.title.isNotEmpty == true ? summary!.title : l10n.untitledChat;
    final sub = [
      if (summary?.agent.isNotEmpty == true) summary!.agent,
      if (summary?.dir.isNotEmpty == true) folderName(summary!.dir),
      if (summary?.device.isNotEmpty == true) summary!.device,
    ].join(' · ');

    final titleW = Column(mainAxisSize: MainAxisSize.min, children: [
      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: t.text)),
      if (sub.isNotEmpty) Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: t.muted, fontWeight: FontWeight.w400)),
    ]);
    final toolsToggle = BarIcon(
      ios: _showTools ? CupertinoIcons.wrench_fill : CupertinoIcons.wrench,
      material: _showTools ? Icons.build_circle : Icons.build_circle_outlined,
      tooltip: _showTools ? l10n.hideTools : l10n.showTools,
      onPressed: () => setState(() => _showTools = !_showTools),
    );

    final thread = _loading
        ? const Center(child: Spinner(size: 22))
        : (_failed && body == null)
            ? Center(child: TextAction(label: l10n.chatLoadFailed, onPressed: _load))
            : ListView(
                reverse: true,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                children: [
                  for (final j in jobs.reversed) _JobBubble(job: j),
                  for (final a in approvals) ApprovalCard(approval: a),
                  for (final m in shown.reversed) _Message(msg: m),
                ],
              );
    // Size bubbles from the text column for readable lines on wide screens.
    final list = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: LayoutBuilder(builder: (_, c) => _PaneWidth(width: c.maxWidth, child: thread)),
      ),
    );

    final composer = deleted
        ? const SizedBox.shrink()
        : Container(
            decoration: BoxDecoration(color: t.bg, border: Border(top: BorderSide(color: t.border, width: .5))),
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: SafeArea(
              top: false,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: AdaptiveField(
                    controller: _text,
                    placeholder: busy ? l10n.composerHintBusy : l10n.composerHint,
                    maxLines: 6,
                  ),
                ),
                const SizedBox(width: 6),
                ios
                    ? CupertinoButton(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(40, 40),
                        onPressed: _send,
                        child: Icon(CupertinoIcons.arrow_up_circle_fill, size: 34, color: t.accent, semanticLabel: l10n.send),
                      )
                    : IconButton.filled(onPressed: _send, icon: const Icon(Icons.arrow_upward), tooltip: l10n.send),
              ]),
            ),
          );

    final content = Column(children: [
      if (busy) LinearProgressIndicator(minHeight: 2, color: t.accent, backgroundColor: t.border),
      Expanded(child: list),
      composer,
    ]);

    if (ios) {
      return CupertinoPageScaffold(
        backgroundColor: t.bg,
        navigationBar: CupertinoNavigationBar(
          middle: titleW,
          trailing: toolsToggle,
          previousPageTitle: widget.embedded ? null : l10n.navChats,
          automaticallyImplyLeading: !widget.embedded,
          backgroundColor: t.bg.withValues(alpha: .94),
          border: Border(bottom: BorderSide(color: t.border, width: .5)),
        ),
        child: SafeArea(bottom: false, child: Material(type: MaterialType.transparency, child: content)),
      );
    }
    return Scaffold(
      appBar: AppBar(title: titleW, centerTitle: false, automaticallyImplyLeading: !widget.embedded, actions: [toolsToggle]),
      body: content,
    );
  }
}

/// User turns sit on the right in a soft bubble; the agent's answer reads as
/// plain text, the way the desktop shows it.
class _Message extends StatelessWidget {
  const _Message({required this.msg});
  final ChatMessage msg;

  @override
  Widget build(BuildContext context) {
    final t = Tok.of(context);
    final w = _paneWidth(context);
    switch (msg.role) {
      case ChatRole.user:
        return Align(
          alignment: Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.only(top: 10, bottom: 4, left: 40),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            constraints: BoxConstraints(maxWidth: w * .82),
            decoration: BoxDecoration(color: t.userBubble, borderRadius: BorderRadius.circular(16)),
            child: SelectableText(msg.text, style: TextStyle(color: t.text, fontSize: 15, height: 1.35)),
          ),
        );
      case ChatRole.assistant:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Md(msg.text),
        );
      case ChatRole.tool:
        final text = msg.tool.isNotEmpty ? '${msg.tool}  ${msg.text}' : msg.text;
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(border: Border(left: BorderSide(color: t.border, width: 2))),
          child: Text(text.length > 600 ? '${text.substring(0, 600)}…' : text,
              maxLines: 8, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: monoFamily(context), fontSize: 11.5, color: t.muted, height: 1.35)),
        );
      case ChatRole.notice:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(msg.text, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: t.muted)),
        );
      case ChatRole.error:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(border: Border.all(color: t.danger.withValues(alpha: .5)), borderRadius: BorderRadius.circular(8)),
          child: Text(msg.text, style: TextStyle(color: t.danger, fontSize: 13)),
        );
    }
  }
}

class _JobBubble extends StatelessWidget {
  const _JobBubble({required this.job});
  final Job job;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final failed = job.state == 'failed';
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(top: 10, bottom: 4, left: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(maxWidth: _paneWidth(context) * .82),
        decoration: BoxDecoration(
          color: t.userBubble.withValues(alpha: .5),
          border: Border.all(color: failed ? t.danger : t.gold.withValues(alpha: .7)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(job.text, style: TextStyle(color: t.text, fontSize: 15, height: 1.35)),
          const SizedBox(height: 3),
          Text(jobStateLabel(l10n, job), style: TextStyle(fontSize: 11, color: failed ? t.danger : t.muted)),
        ]),
      ),
    );
  }
}

double _paneWidth(BuildContext context) => _PaneWidth.of(context) ?? MediaQuery.sizeOf(context).width;

class _PaneWidth extends InheritedWidget {
  const _PaneWidth({required this.width, required super.child});
  final double width;

  static double? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_PaneWidth>()?.width;

  @override
  bool updateShouldNotify(_PaneWidth old) => old.width != width;
}
