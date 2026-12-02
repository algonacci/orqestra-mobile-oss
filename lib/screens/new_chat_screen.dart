import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../state/models.dart';
import '../state/session.dart';
import '../state/store.dart';
import '../theme/tokens.dart';
import '../utils/format.dart';
import '../utils/toast_helper.dart';
import '../widgets/adaptive.dart';

/// Asks a desktop (default: the executor set in Settings) to open a chat in
/// one of its projects and run the first prompt. The desktop resolves the
/// folder itself; the phone only sends the project ID (OM-013). Projects
/// without a folder are not offered: a desktop would refuse them.
class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  final _text = TextEditingController();
  Rec? _project;
  String _runtime = kRuntimes.first;
  String? _device;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _runtime = p.getString(PrefKeys.lastRuntime) ?? _runtime;
        _device = p.getString(PrefKeys.executor);
      });
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String? _target(List<String> devices) => _device != null && devices.contains(_device) ? _device : defaultExecutor(devices);

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final device = _target(context.read<Session>().devices);
    if (_project == null) return ToastHelper.show(context, title: l10n.newChatPickProject);
    if (device == null) return ToastHelper.show(context, title: l10n.newChatNoDevice);
    if (_text.text.trim().isEmpty) return ToastHelper.show(context, title: l10n.newChatNoPrompt);
    setState(() => _sending = true);
    HapticFeedback.mediumImpact();
    final p = await SharedPreferences.getInstance();
    await p.setString(PrefKeys.lastRuntime, _runtime);
    if (!mounted) return;
    await context.read<AppStore>().newChat(projectId: _project!.id, runtime: _runtime, device: device, text: _text.text.trim());
    if (!mounted) return;
    ToastHelper.show(context, title: l10n.newChatSent(device));
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final store = context.watch<AppStore>();
    final devices = context.watch<Session>().devices;
    final entities = {for (final e in store.entities) e.id: e.s('name')};
    final projects = store.projects.where((p) => p.s('context_dir').isNotEmpty).toList();
    final device = _target(devices);

    String projectLabel(Rec p) => entities[p.s('entity')] == null ? p.s('name') : '${p.s('name')} · ${entities[p.s('entity')]}';

    final form = [
      Section(
        footer: projects.isEmpty ? l10n.newChatNoProjects : null,
        children: [
          Tile(
            title: l10n.newChatProject,
            info: _project == null ? l10n.choose : _project!.s('name'),
            onTap: projects.isEmpty
                ? null
                : () async {
                    final p = await pickOne<Rec>(context,
                        title: l10n.newChatProject,
                        options: projects,
                        label: projectLabel,
                        detail: (p) => folderName(p.s('context_dir')),
                        selected: _project,
                        cancel: l10n.cancelButton);
                    if (p != null && mounted) setState(() => _project = p);
                  },
          ),
          Tile(
            title: l10n.newChatAgent,
            info: _runtime,
            onTap: () async {
              final r = await pickOne<String>(context,
                  title: l10n.newChatAgent, options: kRuntimes, label: (r) => r, selected: _runtime, cancel: l10n.cancelButton);
              if (r != null && mounted) setState(() => _runtime = r);
            },
          ),
          Tile(
            title: l10n.newChatDevice,
            info: device ?? l10n.none,
            onTap: devices.isEmpty
                ? null
                : () async {
                    final d = await pickOne<String>(context,
                        title: l10n.newChatDevice, options: devices, label: (d) => d, selected: device, cancel: l10n.cancelButton);
                    if (d != null && mounted) setState(() => _device = d);
                  },
          ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.newChatPrompt.toUpperCase(),
              style: TextStyle(fontFamily: monoFamily(context), fontSize: 11, letterSpacing: 1.1, color: t.muted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          AdaptiveField(controller: _text, placeholder: l10n.newChatPromptHint, minLines: 6, maxLines: 14),
        ]),
      ),
    ];

    if (isIOS(context)) {
      return CupertinoPageScaffold(
        backgroundColor: t.bg,
        navigationBar: CupertinoNavigationBar(
          middle: Text(l10n.newChat),
          leading: CupertinoButton(padding: EdgeInsets.zero, onPressed: () => context.pop(), child: Text(l10n.cancelButton)),
          trailing: _sending
              ? const CupertinoActivityIndicator()
              : CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _submit,
                  child: Text(l10n.newChatStart, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
          backgroundColor: t.bg.withValues(alpha: .94),
          border: Border(bottom: BorderSide(color: t.border, width: .5)),
        ),
        child: SafeArea(child: Material(type: MaterialType.transparency, child: ListView(children: form))),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.newChat)),
      body: ListView(children: [
        ...form,
        Padding(padding: const EdgeInsets.all(16), child: PrimaryButton(label: l10n.newChatStart, busy: _sending, onPressed: _submit)),
      ]),
    );
  }
}

/// The first signed-in desktop is the executor until one is picked in Settings.
String? defaultExecutor(List<String> devices) {
  if (devices.isEmpty) return null;
  return devices.first;
}
