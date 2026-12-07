import 'dart:async';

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
import '../../widgets/approval_card.dart';
import '../../widgets/capture_sheet.dart';
import '../../widgets/layout.dart';
import '../../widgets/quick_prompt.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = context.watch<AppStore>();
    final t = Tok.of(context);
    final runs = store.activeRuns;
    final projects = store.projects;
    final entities = store.entities;

    // Unfolded: what needs the owner now on the left, the work map on the right.
    final wide = widthClassOf(context) == WidthClass.expanded;
    final now = <Widget>[
      _Status(store: store),
      const QuickPrompt(),
      if (store.approvals.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(children: [for (final a in store.approvals) ApprovalCard(approval: a)]),
        ),
      if (store.openJobs.isNotEmpty) Section(label: l10n.sectionJobs, children: [for (final j in store.openJobs) JobTile(job: j)]),
      _Runs(runs: runs),
    ];
    final work = <Widget>[
      if (entities.isEmpty) Section(label: l10n.sectionEntities, children: [EmptyNote(l10n.emptyEntities)]),
      for (final ent in entities)
        if (projects.any((p) => p.s('entity') == ent.id))
          Section(
            label: ent.s('name'),
            children: [
              for (final p in projects.where((p) => p.s('entity') == ent.id))
                Tile(
                  title: p.s('name'),
                  subtitle: p.s('context_dir').isEmpty ? l10n.projectNoFolder : folderName(p.s('context_dir')),
                  info: _status(l10n, p.s('status')),
                ),
            ],
          ),
    ];

    return AdaptivePage(
      title: l10n.navCommand,
      onRefresh: store.sync,
      actions: [
        BarIcon(
          ios: CupertinoIcons.square_pencil,
          material: Icons.edit_note,
          tooltip: l10n.captureTitle,
          onPressed: () => showCaptureSheet(context),
        ),
      ],
      maxContentWidth: wide ? 1200 : 720,
      slivers: [
        if (wide)
          SliverToBoxAdapter(
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: now)),
              const SizedBox(width: 8),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: work)),
            ]),
          )
        else
          for (final w in [...now, ...work]) SliverToBoxAdapter(child: w),
        SliverToBoxAdapter(child: SizedBox(height: 8, child: ColoredBox(color: t.bg))),
      ],
    );
  }

  String _status(AppLocalizations l10n, String s) => switch (s) {
        'active' => l10n.statusActive,
        'planned' => l10n.statusPlanned,
        'paused' => l10n.statusPaused,
        'done' => l10n.statusDone,
        'cancelled' => l10n.statusCancelled,
        _ => s,
      };
}

class _Runs extends StatefulWidget {
  const _Runs({required this.runs});
  final List<Rec> runs;

  @override
  State<_Runs> createState() => _RunsState();
}

class _RunsState extends State<_Runs> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(_Runs old) {
    super.didUpdateWidget(old);
    _schedule();
  }

  void _schedule() {
    if (widget.runs.isEmpty) {
      _tick?.cancel();
      _tick = null;
    } else {
      _tick ??= Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = context.read<AppStore>();
    final now = DateTime.now();
    return Section(
      label: l10n.sectionRuns,
      children: widget.runs.isEmpty
          ? [EmptyNote(l10n.emptyRuns)]
          : [
              for (final r in widget.runs)
                Tile(
                  leading: const Spinner(size: 16),
                  title: r.s('prompt').isEmpty ? r.s('runtime') : r.s('prompt'),
                  subtitle: [r.s('runtime'), if (r.s('model').isNotEmpty) r.s('model')].join(' · '),
                  info: elapsedClock(now.difference(DateTime.fromMillisecondsSinceEpoch(r.i('started_at')))),
                  onTap: store.chat(r.s('session')) == null ? null : () => context.go(chatPath(r.s('session'))),
                ),
            ],
    );
  }
}

/// One line under the title: counts that matter, and the sync state.
class _Status extends StatelessWidget {
  const _Status({required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final waiting = store.approvals.length;
    final inbox = store.openInbox.length;
    final running = store.activeRuns.length;
    final sync = store.syncing
        ? l10n.syncing
        : store.lastSyncMs == 0
            ? l10n.neverSynced
            : l10n.lastSynced(ago(context, store.lastSyncMs));
    final parts = [
      if (waiting > 0) l10n.statusWaiting(waiting),
      l10n.statusInbox(inbox),
      l10n.statusRunning(running),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(parts.join(' · '), style: TextStyle(fontSize: 15, color: t.text, fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text(
          [sync, if (store.unsent > 0) l10n.unsentCount(store.unsent), if (store.lastError != null) l10n.syncFailed].join(' · '),
          style: TextStyle(fontSize: 12, color: store.lastError != null ? t.danger : t.muted),
        ),
      ]),
    );
  }
}

/// A message or new chat sent from the phone and where it stands.
class JobTile extends StatelessWidget {
  const JobTile({required this.job, super.key});
  final Job job;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    return Tile(
      leading: job.state == 'failed'
          ? Icon(isIOS(context) ? CupertinoIcons.exclamationmark_circle : Icons.error_outline, color: t.danger, size: 20)
          : (job.state == 'claimed' ? const Spinner(size: 16) : Icon(isIOS(context) ? CupertinoIcons.clock : Icons.schedule, color: t.muted, size: 20)),
      title: job.text,
      subtitle: jobStateLabel(l10n, job),
      onTap: job.chatUid.isEmpty ? null : () => context.go(chatPath(job.chatUid)),
    );
  }
}

String jobStateLabel(AppLocalizations l10n, Job j) => switch (j.state) {
      'unsent' => l10n.jobUnsent,
      'pending' => l10n.jobPending(j.device),
      'claimed' => l10n.jobClaimed(j.device),
      'done' => l10n.jobDone,
      'failed' => l10n.jobFailed(j.error),
      _ => j.state,
    };
