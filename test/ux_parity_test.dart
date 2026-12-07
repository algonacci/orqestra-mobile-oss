import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orqestra_mobile/api/orq_api.dart';
import 'package:orqestra_mobile/dev/demo.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:orqestra_mobile/providers/theme_manager.dart';
import 'package:orqestra_mobile/router/app_router.dart';
import 'package:orqestra_mobile/state/models.dart';
import 'package:orqestra_mobile/state/session.dart';
import 'package:orqestra_mobile/state/store.dart';
import 'package:orqestra_mobile/theme/tokens.dart';
import 'package:orqestra_mobile/utils/format.dart';
import 'package:orqestra_mobile/widgets/quick_prompt.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

late AppStore _store;

Future<void> _app(WidgetTester tester, Size size, String location) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  final api = OrqApi();
  final session = Session(api);
  _store = AppStore(api, session);
  fillDemo(session, _store);
  final router = buildRouter(session);
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeManager()),
      ChangeNotifierProvider.value(value: session),
      ChangeNotifierProvider.value(value: _store),
    ],
    child: MaterialApp.router(
      theme: buildTheme(Brightness.light),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('id'), Locale('en')],
      locale: const Locale('id'),
      routerConfig: router,
    ),
  ));
  router.go(location);
  await _settle(tester);
}

// Spinners never settle; a fixed second covers every transition.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _done(WidgetTester tester) async {
  _store.stop();
  await tester.pumpWidget(const SizedBox());
  tester.view.reset();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the Inbox shows a session\'s repeated runs once, failures first', () {
    final store = AppStore(OrqApi(), Session(OrqApi()));
    store.demo(records: [
      Rec('inbox', 'old', 0, {'kind': 'run_done', 'session_id': 's1', 'title': 'lama', 'created_at': 100}),
      Rec('inbox', 'new', 0, {'kind': 'run_done', 'session_id': 's1', 'title': 'baru', 'created_at': 300}),
      Rec('inbox', 'fail', 0, {'kind': 'run_failed', 'session_id': 's2', 'title': 'gagal', 'created_at': 50}),
      Rec('inbox', 'note', 0, {'kind': 'note', 'title': 'ide', 'created_at': 400}),
      Rec('inbox', 'done', 0, {'kind': 'run_done', 'session_id': 's3', 'title': 'tutup', 'created_at': 500, 'resolved_at': 600}),
    ], chats: [], approvals: [], jobs: [], chatBody: {});
    expect(store.openInbox.map((e) => e.id), ['fail', 'note', 'new']);
  });

  test('run time reads as a clock', () {
    expect(elapsedClock(const Duration(seconds: 42)), '0:42');
    expect(elapsedClock(const Duration(minutes: 12, seconds: 5)), '12:05');
    expect(elapsedClock(const Duration(hours: 1, minutes: 2, seconds: 3)), '1:02:03');
    expect(elapsedClock(const Duration(seconds: -5)), '0:00');
  });

  testWidgets('a prompt thrown from the Command Center becomes a new chat job and the page stays', (tester) async {
    await _app(tester, const Size(400, 900), '/home');
    expect(find.text('Event terbaru'), findsNothing);
    expect(find.textContaining('4:0'), findsOneWidget);
    await tester.enterText(find.descendant(of: find.byType(QuickPrompt), matching: find.byType(TextField)), 'cek log deploy');
    await tester.tap(find.descendant(of: find.byType(QuickPrompt), matching: find.byTooltip('Kirim')));
    await _settle(tester);
    final job = _store.recentJobs.first;
    expect(job.text, 'cek log deploy');
    expect(job.device, 'studio-mac');
    expect(find.byType(QuickPrompt), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // the toast's timer
    await _done(tester);
  });

  testWidgets('working chats are listed above the rest', (tester) async {
    await _app(tester, const Size(400, 900), '/chats');
    final running = tester.getTopLeft(find.text('SEDANG BERJALAN')).dy;
    final rest = tester.getTopLeft(find.text('SESI')).dy;
    final working = tester.getTopLeft(find.text('Flaky checkout test')).dy;
    final idle = tester.getTopLeft(find.text('December leave summary')).dy;
    expect(running < working && working < rest && rest < idle, isTrue);
    await _done(tester);
  });

  for (final w in [400.0, 700.0]) {
    testWidgets('bottom bar and rail offer the same places at $w dp (AL-002)', (tester) async {
      await _app(tester, Size(w, 900), '/home');
      for (final label in ['Command', 'Inbox', 'Chat', 'Pengaturan']) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      await _done(tester);
    });
  }
}
