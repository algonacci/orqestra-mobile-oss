import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../state/store.dart';
import '../theme/tokens.dart';
import '../widgets/layout.dart';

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
        _Tab(AppRoutes.home, CupertinoIcons.square_grid_2x2, CupertinoIcons.square_grid_2x2_fill, Icons.dashboard_outlined, l10n.navCommandShort),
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

  bool get _inChat => GoRouterState.of(context).uri.path.startsWith('${AppRoutes.chats}/');

  // Let the router close a chat before handling back at the tab level.
  @override
  Future<bool> didPopRoute() async {
    if (isIOS(context) || _inChat) return false;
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

    if (widthClassOf(context) != WidthClass.compact) {
      final ios = isIOS(context);
      final rail = NavigationRail(
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(tabs[i].route),
        labelType: NavigationRailLabelType.all,
        backgroundColor: t.bg,
        indicatorColor: t.attention,
        selectedIconTheme: IconThemeData(color: t.accent),
        unselectedIconTheme: IconThemeData(color: t.muted),
        selectedLabelTextStyle: TextStyle(color: t.accent, fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelTextStyle: TextStyle(color: t.muted, fontSize: 12),
        destinations: [
          for (var i = 0; i < tabs.length; i++)
            NavigationRailDestination(
              icon: badge(Icon(ios ? tabs[i].ios : tabs[i].material), badges[i]),
              selectedIcon: badge(Icon(ios ? tabs[i].iosActive : tabs[i].material), badges[i]),
              label: Text(tabs[i].label),
            ),
        ],
      );
      return Scaffold(
        backgroundColor: t.bg,
        body: Row(children: [
          SafeArea(right: false, child: rail),
          VerticalDivider(width: 1, thickness: .5, color: t.border),
          // The scaffold body has already accounted for the keyboard.
          Expanded(child: Builder(builder: (c) => MediaQuery.removePadding(context: c, removeLeft: true, child: widget.child))),
        ]),
      );
    }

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

    // A chat on a narrow screen gets the whole height for its composer.
    return Scaffold(body: widget.child, bottomNavigationBar: _inChat ? null : bar);
  }
}
