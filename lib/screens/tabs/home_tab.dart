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

/// Command Center, read-only: what waits on the owner, what is running,
/// what just happened, and the projects per entity.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = context.watch<AppStore>();
    final t = Tok.of(context);
    final runs = store.activeRuns;
    final events = store.recentEvents(8);
    final projects = store.projects;
    final entities = store.entities;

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
      slivers: [
        SliverToBoxAdapter(child: _Status(store: store)),
        if (store.approvals.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(children: [for (final a in store.approvals) ApprovalCard(approval: a)]),
            ),
          ),
        if (store.openJobs.isNotEmpty)
          SliverToBoxAdapter(
            child: Section(label: l10n.sectionJobs, children: [for (final j in store.openJobs) JobTile(job: j)]),
          ),
        SliverToBoxAdapter(
          child: Section(
            label: l10n.sectionRuns,
            children: runs.isEmpty
                ? [EmptyNote(l10n.emptyRuns)]
                : [
                    for (final r in runs)
                      Tile(
                        leading: const Spinner(size: 16),
                        title: r.s('prompt').isEmpty ? r.s('runtime') : r.s('prompt'),
                        subtitle: [r.s('runtime'), if (r.s('model').isNotEmpty) r.s('model'), ago(context, r.i('started_at'))].join(' · '),
                        onTap: store.chat(r.s('session')) == null ? null : () => context.push('${AppRoutes.chat}/${r.s('session')}'),
                      ),
                  ],
          ),
        ),
        SliverToBoxAdapter(
          child: Section(
            label: l10n.sectionEvents,
            children: events.isEmpty
                ? [EmptyNote(l10n.emptyEvents)]
                : [
                    for (final e in events)
                      Tile(
                        title: e.s('summary').isEmpty ? e.s('kind') : e.s('summary'),
                        info: ago(context, e.i('at')),
                        maxLines: 2,
                      ),
                  ],
          ),
        ),
        if (entities.isEmpty)
          SliverToBoxAdapter(child: Section(label: l10n.sectionEntities, children: [EmptyNote(l10n.emptyEntities)])),
        for (final ent in entities)
          if (projects.any((p) => p.s('entity') == ent.id))
            SliverToBoxAdapter(
              child: Section(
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
            ),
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
      onTap: job.chatUid.isEmpty ? null : () => context.push('${AppRoutes.chat}/${job.chatUid}'),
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
