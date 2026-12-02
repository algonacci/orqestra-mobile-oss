import 'package:flutter/material.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../constants/app_constants.dart';
import '../../providers/theme_manager.dart';
import '../../state/session.dart';
import '../../state/store.dart';
import '../../theme/tokens.dart';
import '../../widgets/adaptive.dart';
import '../new_chat_screen.dart' show defaultExecutor;

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  String? _executor;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _executor = p.getString(PrefKeys.executor));
    });
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await confirm(context,
        title: l10n.signOutTitle, message: l10n.signOutMessage, ok: l10n.signOut, cancel: l10n.cancelButton, destructive: true);
    if (!ok || !mounted) return;
    final store = context.read<AppStore>();
    await context.read<Session>().signOut();
    await store.wipe();
  }

  /// Changing the server signs out and wipes the cache; the new URL is typed
  /// on the login screen, where the old one is prefilled.
  Future<void> _changeServer() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await confirm(context,
        title: l10n.changeServerTitle, message: l10n.changeServerMessage, ok: l10n.changeServer, cancel: l10n.cancelButton, destructive: true);
    if (!ok || !mounted) return;
    final store = context.read<AppStore>();
    await context.read<Session>().signOut();
    await store.wipe();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final themeManager = context.watch<ThemeManager>();
    final session = context.watch<Session>();
    final executor = _executor != null && session.devices.contains(_executor) ? _executor : defaultExecutor(session.devices);

    return AdaptivePage(
      title: l10n.settingsLabel,
      slivers: [
        SliverToBoxAdapter(
          child: Section(label: l10n.accountTitle, children: [
            Tile(title: session.email, subtitle: Session.deviceName, chevron: false),
            Tile(title: l10n.serverTitle, subtitle: session.serverUrl, onTap: _changeServer),
          ]),
        ),
        SliverToBoxAdapter(
          child: Section(label: l10n.executorTitle, footer: l10n.executorSubtitle, children: [
            if (session.devices.isEmpty) EmptyNote(l10n.newChatNoDevice),
            for (final d in session.devices)
              Tile(
                title: d,
                trailing: d == executor ? Icon(Icons.check, color: t.accent, size: 20) : null,
                chevron: false,
                onTap: () async {
                  final p = await SharedPreferences.getInstance();
                  await p.setString(PrefKeys.executor, d);
                  if (mounted) setState(() => _executor = d);
                },
              ),
          ]),
        ),
        SliverToBoxAdapter(
          child: Section(label: l10n.appearanceTitle, children: [
            Tile(
              title: l10n.darkModeTitle,
              trailing: AdaptiveSwitch(value: themeManager.isDarkMode, onChanged: (_) => themeManager.toggleTheme()),
              chevron: false,
            ),
            Tile(
              title: l10n.languageTitle,
              trailing: Segmented<String>(
                values: const ['id', 'en'],
                labels: [l10n.languageIndonesianShort, l10n.languageEnglishShort],
                selected: themeManager.locale.languageCode,
                onChanged: (v) => themeManager.setLocale(Locale(v)),
              ),
              chevron: false,
            ),
          ]),
        ),
        SliverToBoxAdapter(
          child: Section(children: [
            Tile(title: l10n.versionTitle, info: AppInfo.version, chevron: false),
          ]),
        ),
        SliverToBoxAdapter(
          child: Section(children: [
            Tile(title: l10n.signOut, titleStyle: TextStyle(color: t.danger), chevron: false, onTap: _signOut),
          ]),
        ),
      ],
    );
  }
}
