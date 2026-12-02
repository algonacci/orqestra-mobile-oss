import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../state/store.dart';
import '../theme/tokens.dart';

/// The tab bar (native on each platform) plus the sync loop, which runs only
/// while the app is in front. Each tab draws its own navigation bar.
class MainLayout extends StatefulWidget {
  const MainLayout({required this.child, super.key});

  final Widget child;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _Tab {
  const _Tab(this.route, this.ios, this.iosActive, this.material, this.label);
  final String route;
  final IconData ios, iosActive, material;
  final String label;
}

class _MainLayoutState extends State<MainLayout> with WidgetsBindingObserver {
  bool _isExiting = false;

  List<_Tab> _tabs(AppLocalizations l10n) => [
        _Tab(AppRoutes.home, CupertinoIcons.square_grid_2x2, CupertinoIcons.square_grid_2x2_fill, Icons.dashboard_outlined, l10n.navCommand),
        _Tab(AppRoutes.inbox, CupertinoIcons.tray, CupertinoIcons.tray_fill, Icons.inbox_outlined, l10n.navInbox),
        _Tab(AppRoutes.chats, CupertinoIcons.chat_bubble_2, CupertinoIcons.chat_bubble_2_fill, Icons.forum_outlined, l10n.navChats),
        _Tab(AppRoutes.settings, CupertinoIcons.gear, CupertinoIcons.gear_solid, Icons.settings_outlined, l10n.settingsLabel),
      ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AppStore>().start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final store = context.read<AppStore>();
    if (state == AppLifecycleState.resumed) {
      store.start();
    } else if (state == AppLifecycleState.paused) {
      store.stop();
    }
  }

  int _index(List<_Tab> tabs) {
    final path = GoRouterState.of(context).uri.path;
    final i = tabs.indexWhere((t) => path.startsWith(t.route));
    return i >= 0 ? i : 0;
  }

  // Android back: to the first tab, then twice to leave.
  @override
  Future<bool> didPopRoute() async {
    if (isIOS(context)) return false;
    final l10n = AppLocalizations.of(context)!;
    final tabs = _tabs(l10n);
    if (_index(tabs) != 0) {
      context.go(tabs[0].route);
      return true;
    }
    if (_isExiting) {
      SystemNavigator.pop();
      return true;
    }
    setState(() => _isExiting = true);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.pressBackAgain), duration: AppDurations.exitWarning))
        .closed
        .then((_) {
      if (mounted) setState(() => _isExiting = false);
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final tabs = _tabs(l10n);
    final index = _index(tabs);
    final store = context.watch<AppStore>();
    final badges = [store.approvals.length, store.openInbox.where((e) => e.i('read_at') == 0).length, 0, 0];

    Widget badge(Widget icon, int n) => n == 0 ? icon : Badge(label: Text('$n'), backgroundColor: t.danger, child: icon);

    final bar = isIOS(context)
        ? CupertinoTabBar(
            currentIndex: index,
            onTap: (i) => context.go(tabs[i].route),
            activeColor: t.accent,
            inactiveColor: t.muted,
            backgroundColor: t.bg.withValues(alpha: .94),
            border: Border(top: BorderSide(color: t.border, width: .5)),
            items: [
              for (var i = 0; i < tabs.length; i++)
                BottomNavigationBarItem(
                  icon: badge(Icon(tabs[i].ios), badges[i]),
                  activeIcon: badge(Icon(tabs[i].iosActive), badges[i]),
                  label: tabs[i].label,
                ),
            ],
          )
        : NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (i) => context.go(tabs[i].route),
            destinations: [
              for (var i = 0; i < tabs.length; i++)
                NavigationDestination(icon: badge(Icon(tabs[i].material), badges[i]), label: tabs[i].label),
            ],
          );

    return Scaffold(body: widget.child, bottomNavigationBar: bar);
  }
}
