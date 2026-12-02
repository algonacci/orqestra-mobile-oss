import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../providers/theme_manager.dart';
import '../state/models.dart';
import '../state/session.dart';
import '../state/store.dart';

/// Synthetic data for looking at screens in a simulator without an account:
/// `flutter run --dart-define=ORQ_DEMO=1`. Never part of a release build
/// (OM-015).
const bool kDemo = !kReleaseMode && bool.fromEnvironment('ORQ_DEMO');

void fillDemo(Session session, AppStore store) {
  final now = DateTime.now().millisecondsSinceEpoch;
  int ago(int min) => now - min * 60000;
  session
    ..token = 'demo'
    ..email = 'you@example.com'
    ..serverUrl = 'https://sync.example.com'
    ..devices = ['studio-mac', 'build-box', 'office-pc'];
  store.demo(
    records: [
      Rec('entity', 'e1', now, {'name': 'Acme'}),
      Rec('entity', 'e2', now, {'name': 'Northwind'}),
      Rec('project', 'p1', now, {'name': 'Acme Billing', 'entity': 'e1', 'status': 'active', 'context_dir': '~/notes/acme/billing'}),
      Rec('project', 'p2', now, {'name': 'Acme Website', 'entity': 'e1', 'status': 'active', 'context_dir': '~/notes/acme/website'}),
      Rec('project', 'p3', now, {'name': 'Acme Payroll', 'entity': 'e1', 'status': 'planned', 'context_dir': ''}),
      Rec('project', 'p4', now, {'name': 'Northwind Shop', 'entity': 'e2', 'status': 'active', 'context_dir': '~/notes/northwind/shop'}),
      Rec('run', 'r1', now, {'session': 'c1', 'runtime': 'claude', 'model': 'opus', 'status': 'running', 'prompt': 'Fix the flaky checkout test', 'started_at': ago(4)}),
      Rec('event', 'v1', now, {'at': ago(2), 'kind': 'run.started', 'summary': 'Run started · Fix the flaky checkout test'}),
      Rec('event', 'v2', now, {'at': ago(38), 'kind': 'project.context_dir', 'summary': 'Context folder for Acme Billing · ~/notes/acme/billing'}),
      Rec('event', 'v3', now, {'at': ago(190), 'kind': 'run.done', 'summary': 'Run finished · Weekly sales summary for Northwind Shop'}),
      Rec('inbox', 'i1', now, {'kind': 'run_failed', 'title': 'Build failed: go vet found 2 issues', 'body': 'vet: ./main.go:41: unreachable code', 'created_at': ago(12)}),
      Rec('inbox', 'i2', now, {'kind': 'run_done', 'title': 'November sales report is ready', 'body': '', 'created_at': ago(70), 'read_at': ago(60)}),
      Rec('inbox', 'i3', now, {'kind': 'note', 'title': 'Idea: daily order summary by email', 'body': 'Idea: daily order summary by email', 'created_at': ago(300)}),
    ],
    chats: [
      ChatSummary(uid: 'c1', updatedMs: ago(1), device: 'studio-mac', title: 'Flaky checkout test', agent: 'claude', dir: '/x/northwind-shop', last: 'The test clicks before the cart has loaded…', running: true, loaded: true),
      ChatSummary(uid: 'c2', updatedMs: ago(55), device: 'build-box', title: 'December leave summary', agent: 'opencode', dir: '/x/acme-payroll', last: 'I made a table per team.', loaded: true),
      ChatSummary(uid: 'c3', updatedMs: ago(1500), device: 'studio-mac', title: 'Billing plan pricing', agent: 'codex', dir: '/x/acme-billing', last: 'Margins per plan are in the sheet.', loaded: true),
    ],
    approvals: [
      Approval('a1', 'c1', 'studio-mac', 'Bash', 'go test ./... -run TestCheckout -count=1', ago(1), now + 1800000),
    ],
    jobs: [
      Job({'id': 'j1', 'kind': 'new_chat', 'state': 'claimed', 'device': 'studio-mac', 'text': 'Check why the nightly backup is slow', 'created_ms': ago(1), 'updated_ms': ago(1)}),
    ],
    chatBody: {
      'title': 'Flaky checkout test',
      'agent': 'claude',
      'running': true,
      'messages': [
        {'role': 0, 'text': 'The checkout test failed again on CI. Find out why.'},
        {'role': 2, 'tool': 'Bash', 'text': 'go test ./checkout/...\nFAIL: button "Pay" not found'},
        {'role': 1, 'text': 'The test clicks Pay before the cart has finished loading, so the button is not there yet. I added a wait for the cart before the click.'},
        {'role': 0, 'text': 'Good, run it again.'},
      ],
    },
  );
}

/// Walks the screens so a simulator screenshot can catch each one.
void cycleDemo(GoRouter router, ThemeManager theme) {
  const stops = ['/home', '/inbox', '/chats', '/chat/c1', '/new-chat', '/settings'];
  var i = 0;
  var dark = false;
  Timer.periodic(const Duration(seconds: 5), (_) {
    i++;
    if (i == stops.length) {
      i = 0;
      dark = !dark;
      if (theme.isDarkMode != dark) theme.toggleTheme();
    }
    router.go(stops[i]);
  });
}
