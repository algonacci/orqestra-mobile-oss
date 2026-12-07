import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../state/models.dart';
import '../state/store.dart';
import '../theme/tokens.dart';
import '../utils/format.dart';
import '../utils/toast_helper.dart';
import 'adaptive.dart';

/// An agent waiting on a desktop for permission. Only "allow once" or
/// "deny" can come from the phone (OM-004).
class ApprovalCard extends StatefulWidget {
  const ApprovalCard({required this.approval, super.key});

  final Approval approval;

  @override
  State<ApprovalCard> createState() => _ApprovalCardState();
}

class _ApprovalCardState extends State<ApprovalCard> {
  bool _busy = false;

  Future<void> _answer(bool allow) async {
    final l10n = AppLocalizations.of(context)!;
    final store = context.read<AppStore>();
    allow ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
    setState(() => _busy = true);
    try {
      final conflict = await store.answer(widget.approval, allow);
      if (!mounted) return;
      ToastHelper.show(context, title: conflict == null ? (allow ? l10n.approvalAllowed : l10n.approvalDenied) : _final(l10n, conflict));
    } catch (_) {
      if (mounted) ToastHelper.show(context, title: l10n.errorNetwork);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _final(AppLocalizations l10n, Map<String, dynamic> c) {
    final a = c['approval'] is Map ? c['approval'] as Map : c;
    final decision = a['decision']?.toString() ?? '';
    final state = a['state']?.toString() ?? '';
    final d = decision == 'allow' ? l10n.decisionAllow : (decision == 'deny' ? l10n.decisionDeny : '');
    if (state == 'answered') return l10n.approvalAlreadyMobile(d);
    if (d.isNotEmpty) return l10n.approvalAlreadyDesktop(d);
    return l10n.approvalExpired;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final a = widget.approval;
    final t = Tok.of(context);
    final ios = isIOS(context);
    final chat = context.select<AppStore, ChatSummary?>((s) => s.chat(a.chatUid));
    final where = [a.device, if (chat != null && chat.title.isNotEmpty) chat.title, ago(context, a.createdMs)].join(' · ');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: t.attention,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.gold.withValues(alpha: .6)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n.approvalWants(a.tool), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: t.text)),
        const SizedBox(height: 2),
        Text(where, style: TextStyle(fontSize: 12, color: t.muted)),
        if (a.summary.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: t.border)),
            child: Text(a.summary,
                maxLines: 10, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: monoFamily(context), fontSize: 12, color: t.text, height: 1.35)),
          ),
        ],
        const SizedBox(height: 4),
        // Wraps onto two lines when a narrow pane cannot fit all three.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 4,
          children: [
            if (a.chatUid.isNotEmpty && chat != null)
              TextAction(label: l10n.openChat, onPressed: () => context.go(chatPath(a.chatUid))),
            Wrap(spacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              TextAction(label: l10n.approvalDeny, destructive: true, onPressed: _busy ? null : () => _answer(false)),
              if (ios)
                CupertinoButton(
                  color: t.accent,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  minimumSize: const Size(44, 36),
                  borderRadius: BorderRadius.circular(9),
                  onPressed: _busy ? null : () => _answer(true),
                  child: _busy ? const CupertinoActivityIndicator() : Text(l10n.approvalAllowOnce, style: TextStyle(color: t.onAccent, fontWeight: FontWeight.w600, fontSize: 15)),
                )
              else
                FilledButton(onPressed: _busy ? null : () => _answer(true), child: Text(l10n.approvalAllowOnce)),
            ]),
          ],
        ),
      ]),
    );
  }
}
