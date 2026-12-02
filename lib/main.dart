import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:toastification/toastification.dart';

import 'api/orq_api.dart';
import 'dev/demo.dart';
import 'providers/connectivity_provider.dart';
import 'providers/theme_manager.dart';
import 'router/app_router.dart';
import 'state/session.dart';
import 'state/store.dart';
import 'theme/tokens.dart';

/// Debug-only logging; release builds log nothing (OM-010, OM-015).
final talker = kDebugMode ? Talker() : null;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final api = OrqApi();
  final session = Session(api);
  final store = AppStore(api, session);
  await session.load();
  if (kDemo) {
    fillDemo(session, store);
  } else if (session.signedIn) {
    await store.load();
  }
  final theme = ThemeManager();
  final router = buildRouter(session);
  if (kDemo) cycleDemo(router, theme);

  runApp(
    ToastificationWrapper(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: theme),
          ChangeNotifierProvider(create: (_) => ConnectivityProvider(enabled: () => api.hasServer)),
          ChangeNotifierProvider.value(value: session),
          ChangeNotifierProvider.value(value: store),
        ],
        child: MyApp(router: router),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    final themeManager = context.watch<ThemeManager>();
    return MaterialApp.router(
      onGenerateTitle: (c) => AppLocalizations.of(c)!.appTitle,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeManager.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('id'), Locale('en')],
      locale: themeManager.locale,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

/// Opens the Talker log panel; debug builds only.
class TalkerFab extends StatelessWidget {
  const TalkerFab({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    return FloatingActionButton.small(
      heroTag: 'talker_fab',
      onPressed: () => context.push('/talker'),
      child: const Icon(Icons.bug_report),
    );
  }
}
