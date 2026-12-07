import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../constants/app_constants.dart';
import '../main.dart';
import '../screens/login_screen.dart';
import '../screens/main_layout.dart';
import '../screens/new_chat_screen.dart';
import '../screens/tabs/chats_tab.dart';
import '../screens/tabs/home_tab.dart';
import '../screens/tabs/inbox_tab.dart';
import '../screens/tabs/settings_tab.dart';
import '../state/session.dart';

GoRouter buildRouter(Session session) => GoRouter(
      debugLogDiagnostics: kDebugMode,
      initialLocation: AppRoutes.home,
      refreshListenable: session,
      observers: kDebugMode && talker != null ? [TalkerRouteObserver(talker!)] : [],
      redirect: (context, state) {
        final atLogin = state.matchedLocation == AppRoutes.login;
        if (!session.signedIn) return atLogin ? null : AppRoutes.login;
        if (atLogin) return AppRoutes.home;
        return null;
      },
      routes: [
        GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
        ShellRoute(
          builder: (_, _, child) => MainLayout(child: child),
          routes: [
            GoRoute(path: AppRoutes.home, pageBuilder: (_, _) => const NoTransitionPage(child: HomeTab())),
            GoRoute(path: AppRoutes.inbox, pageBuilder: (_, _) => const NoTransitionPage(child: InboxTab())),
            GoRoute(
              path: AppRoutes.chats,
              pageBuilder: (_, _) => const NoTransitionPage(child: ChatsTab()),
              routes: [
                // Keep one page key to avoid stacking chats in the detail pane.
                GoRoute(
                  path: ':uid',
                  pageBuilder: (_, s) => MaterialPage(key: const ValueKey('chat'), child: ChatRoute(uid: s.pathParameters['uid']!)),
                ),
              ],
            ),
            GoRoute(path: AppRoutes.settings, pageBuilder: (_, _) => const NoTransitionPage(child: SettingsTab())),
          ],
        ),
        GoRoute(path: AppRoutes.newChat, builder: (_, _) => const NewChatScreen()),
        GoRoute(path: '/chat/:uid', redirect: (_, s) => chatPath(s.pathParameters['uid']!)),
        GoRoute(path: '/', redirect: (_, _) => AppRoutes.home),
        if (kDebugMode && talker != null)
          GoRoute(path: AppRoutes.talker, builder: (_, _) => TalkerScreen(talker: talker!)),
      ],
      errorPageBuilder: (context, state) => MaterialPage(
        child: Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => context.go(AppRoutes.home),
              child: Text(AppLocalizations.of(context)!.pageNotFound),
            ),
          ),
        ),
      ),
    );
