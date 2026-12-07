import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:orqestra_mobile/api/orq_api.dart';
import 'package:orqestra_mobile/dev/demo.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:orqestra_mobile/providers/theme_manager.dart';
import 'package:orqestra_mobile/router/app_router.dart';
import 'package:orqestra_mobile/state/session.dart';
import 'package:orqestra_mobile/state/store.dart';
import 'package:orqestra_mobile/theme/tokens.dart';
import 'package:orqestra_mobile/widgets/layout.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

late GoRouter _router;
late AppStore _store;

Future<void> _app(WidgetTester tester, Size size, String location, {bool signedIn = true}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  final api = OrqApi();
  final session = Session(api);
  _store = AppStore(api, session);
  if (signedIn) fillDemo(session, _store);
  _router = buildRouter(session);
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
      routerConfig: _router,
    ),
  ));
  _router.go(location);
  await _settle(tester);
}

Future<void> _resize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  await _settle(tester);
}

Future<void> _done(WidgetTester tester) async {
  _store.stop();
  await tester.pumpWidget(const SizedBox());
  tester.view.reset();
}

// Spinners never settle; a fixed second covers every transition.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

String get _path => _router.routerDelegate.currentConfiguration.uri.path;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('sign-out clears drafts before reuse with another server', () async {
    final api = OrqApi();
    final session = Session(api);
    final store = AppStore(api, session);
    addTearDown(store.dispose);
    addTearDown(session.dispose);
    store.drafts['example-chat'] = 'Unsent text';
    await store.wipe();
    expect(store.drafts, isEmpty);
  });

  test('width classes switch at 600 and 840 dp (AL-001)', () {
    expect(widthClassFor(599), WidthClass.compact);
    expect(widthClassFor(600), WidthClass.medium);
    expect(widthClassFor(839), WidthClass.medium);
    expect(widthClassFor(840), WidthClass.expanded);
  });

  for (final w in [320.0, 600.0, 840.0, 1200.0]) {
    for (final loc in ['/home', '/inbox', '/chats', '/chats/c1', '/new-chat', '/settings']) {
      testWidgets('no overflow at $w dp on $loc (AL-006)', (tester) async {
        await _app(tester, Size(w, 760), loc);
        expect(tester.takeException(), isNull);
        if (loc == '/chats/c1') {
          tester.view.viewInsets = const FakeViewPadding(bottom: 320);
          await _settle(tester);
          expect(tester.takeException(), isNull);
        }
        await _done(tester);
      }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));
    }
  }

  for (final w in [320.0, 1000.0]) {
    testWidgets('login is a centred column at $w dp (AL-006)', (tester) async {
      await _app(tester, Size(w, 760), '/login', signedIn: false);
      expect(tester.takeException(), isNull);
      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        final field = tester.getRect(fields.at(i));
        expect(field.center.dx, closeTo(w / 2, 1));
        expect(field.width, lessThanOrEqualTo(420));
      }
      await _done(tester);
    });
  }

  testWidgets('folding and unfolding keeps the open chat and its draft (AL-003)', (tester) async {
    await _app(tester, const Size(1000, 800), '/chats/c1');
    expect(find.byType(TwoPane), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'fix lint');
    await _resize(tester, const Size(400, 800));
    expect(find.byType(TwoPane), findsNothing);
    expect(_path, '/chats/c1');
    expect(find.text('fix lint'), findsOneWidget);
    await _resize(tester, const Size(1000, 800));
    expect(find.byType(TwoPane), findsOneWidget);
    expect(find.text('fix lint'), findsOneWidget);
    await _done(tester);
  });

  testWidgets('picking chats in two panes does not stack, back closes the chat (AL-004, K-3)', (tester) async {
    await _app(tester, const Size(1000, 800), '/chats/c1');
    await tester.tap(find.text('December leave summary'));
    await _settle(tester);
    await tester.tap(find.text('Billing plan pricing'));
    await _settle(tester);
    expect(_path, '/chats/c3');
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(_path, '/chats');
    expect(find.text('Pilih chat di kiri'), findsOneWidget);
    await _done(tester);
  });

  testWidgets('a selected chat that no longer exists leaves the pane empty (AL-005)', (tester) async {
    await _app(tester, const Size(1000, 800), '/chats/gone');
    expect(tester.takeException(), isNull);
    expect(find.text('Pilih chat di kiri'), findsOneWidget);
    await _done(tester);
  });
}
