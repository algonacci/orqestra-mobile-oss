
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations_en.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations_id.dart';
import 'package:orqestra_mobile/theme/tokens.dart';
import 'package:orqestra_mobile/widgets/pair_result_view.dart';
import 'package:orqestra_mobile/widgets/pair_verify_view.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      theme: buildTheme(Brightness.light),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  final l10nEn = AppLocalizationsEn();

  testWidgets('verify shows one tile per code character', (tester) async {
    await tester.pumpWidget(_app(const PairVerifyView(
      host: 'martinuss-mac-mini',
      device: 'TECNO KL7',
      code: 'C95B16',
      remaining: Duration(seconds: 108),
      total: Duration(seconds: 130),
      onCancel: _noop,
    )));

    for (final ch in ['C', '9', '5', 'B', '1', '6']) {
      expect(find.text(ch), findsOneWidget, reason: 'tile for $ch');
    }
    expect(find.text('1:48'), findsOneWidget);
    expect(find.textContaining('martinuss-mac-mini'), findsWidgets);
    expect(find.text(l10nEn.pairVerifyTitle), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('${l10nEn.pairCheckCodeLabel}: C95B16')), findsOneWidget);
  });

  testWidgets('verify reads the code and countdown in Indonesian too', (tester) async {
    await tester.pumpWidget(_app(
      PairVerifyView(
        host: 'mac',
        device: 'HP',
        code: 'A1B2C3',
        remaining: const Duration(seconds: 5),
        total: const Duration(seconds: 130),
        onCancel: _noop,
      ),
      locale: const Locale('id'),
    ));

    expect(find.text(AppLocalizationsId().pairVerifyTitle), findsOneWidget);
    expect(find.text('0:05'), findsOneWidget);
  });

  // The desktop shows "<device> wants to sign in. Check code <code>" (Indonesian
  // source: "%s ingin masuk. Kode cek %s"), so the phone quotes that sentence
  // instead of describing a wording the Mac does not use.
  testWidgets('verify quotes the desktop sentence word for word', (tester) async {
    await tester.pumpWidget(_app(const PairVerifyView(
      host: 'martinuss-mac-mini',
      device: 'TECNO KL7',
      code: 'C95B16',
      remaining: Duration(seconds: 108),
      total: Duration(seconds: 130),
      onCancel: _noop,
    )));

    expect(l10nEn.pairVerifyMacShows('TECNO KL7', 'C95B16'), contains('"TECNO KL7 wants to sign in. Check code C95B16"'));
    expect(find.text(l10nEn.pairVerifyMacShows('TECNO KL7', 'C95B16')), findsOneWidget);

    final l10nId = AppLocalizationsId();
    expect(l10nId.pairVerifyMacShows('HP', 'A1B2C3'), contains('"HP ingin masuk. Kode cek A1B2C3"'));
  });

  group('error view', () {
    testWidgets('used QR offers scan again and back', (tester) async {
      var primary = 0;
      var secondary = 0;
      await tester.pumpWidget(_app(PairErrorView(
        kind: PairErrorKind.used,
        onPrimary: () => primary++,
        onSecondary: () => secondary++,
      )));

      expect(find.text(l10nEn.pairErrUsedTitle), findsOneWidget);
      expect(find.text(l10nEn.pairErrUsedBody), findsOneWidget);
      expect(find.text(l10nEn.pairScanAgain), findsOneWidget);

      await tester.tap(find.text(l10nEn.pairScanAgain));
      await tester.tap(find.text(l10nEn.pairBack));
      expect(primary, 1);
      expect(secondary, 1);
    });

    testWidgets('every kind has its own title and body', (tester) async {
      for (final kind in PairErrorKind.values) {
        await tester.pumpWidget(_app(PairErrorView(kind: kind, onPrimary: _noop, onSecondary: _noop)));
        final title = find.text(_title(l10nEn, kind));
        expect(title, findsOneWidget, reason: '$kind title');
        expect(find.text(_body(l10nEn, kind)), findsOneWidget, reason: '$kind body');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a refused camera sends the owner to Settings', (tester) async {
      await tester.pumpWidget(_app(const PairErrorView(
        kind: PairErrorKind.cameraPermission,
        onPrimary: _noop,
        onSecondary: _noop,
      )));

      expect(find.text(l10nEn.pairOpenSettings), findsOneWidget);
      expect(find.text(l10nEn.pairScanAgain), findsNothing);
      expect(find.text(l10nEn.pairErrCameraBody), findsOneWidget);
    });
  });

  testWidgets('success names the desktop and Start leaves the scanner', (tester) async {    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (context) => Scaffold(
                  body: PairSuccessView(host: 'martinuss-mac-mini', onStart: () => Navigator.of(context).pop()),
                ),
              )),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(l10nEn.pairSuccessTitle), findsOneWidget);
    expect(find.text(l10nEn.pairSuccessBody('martinuss-mac-mini')), findsOneWidget);

    await tester.tap(find.text(l10nEn.pairStart));
    await tester.pumpAndSettle();
    expect(find.text(l10nEn.pairSuccessTitle), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('all three screens fit a small phone without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(const PairVerifyView(
      host: 'martinuss-mac-mini',
      device: 'TECNO KL7',
      code: 'C95B16',
      remaining: Duration(seconds: 108),
      total: Duration(seconds: 130),
      onCancel: _noop,
    )));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_app(const PairErrorView(kind: PairErrorKind.denied, onPrimary: _noop, onSecondary: _noop)));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_app(const PairSuccessView(host: 'martinuss-mac-mini', onStart: _noop)));
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}

String _title(AppLocalizationsEn l, PairErrorKind k) => switch (k) {
      PairErrorKind.used => l.pairErrUsedTitle,
      PairErrorKind.denied => l.pairErrDeniedTitle,
      PairErrorKind.timeout => l.pairErrTimeoutTitle,
      PairErrorKind.network => l.pairErrNetworkTitle,
      PairErrorKind.cameraPermission => l.pairErrCameraTitle,
      PairErrorKind.invalid => l.pairErrInvalidTitle,
    };

String _body(AppLocalizationsEn l, PairErrorKind k) => switch (k) {
      PairErrorKind.used => l.pairErrUsedBody,
      PairErrorKind.denied => l.pairErrDeniedBody,
      PairErrorKind.timeout => l.pairErrTimeoutBody,
      PairErrorKind.network => l.pairErrNetworkBody,
      PairErrorKind.cameraPermission => l.pairErrCameraBody,
      PairErrorKind.invalid => l.pairInvalid,
    };
