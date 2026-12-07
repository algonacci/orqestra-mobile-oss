import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../screens/new_chat_screen.dart' show defaultExecutor;
import '../state/models.dart';
import '../state/session.dart';
import '../state/store.dart';
import '../utils/format.dart';
import '../utils/toast_helper.dart';
import 'adaptive.dart';

class QuickPrompt extends StatefulWidget {
  const QuickPrompt({super.key});

  @override
  State<QuickPrompt> createState() => _QuickPromptState();
}

class _QuickPromptState extends State<QuickPrompt> {
  final _text = TextEditingController();
  String? _projectId;
  String _runtime = kRuntimes.first;
  String? _device;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _projectId = p.getString(PrefKeys.lastProject);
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

  List<Rec> _projects(AppStore store) => store.projects.where((p) => p.s('context_dir').isNotEmpty).toList();

  Rec? _project(AppStore store) {
    final ps = _projects(store);
    return ps.where((p) => p.id == _projectId).firstOrNull ?? ps.firstOrNull;
  }

  Future<void> _pick() async {
    final l10n = AppLocalizations.of(context)!;
    final store = context.read<AppStore>();
    final p = await pickOne<Rec>(context,
        title: l10n.newChatProject,
        options: _projects(store),
        label: (p) => p.s('name'),
        detail: (p) => folderName(p.s('context_dir')),
        selected: _project(store),
        cancel: l10n.cancelButton);
    if (p == null || !mounted) return;
    setState(() => _projectId = p.id);
    (await SharedPreferences.getInstance()).setString(PrefKeys.lastProject, p.id);
  }

  Future<void> _send() async {
    if (_sending) return;
    final l10n = AppLocalizations.of(context)!;
    final store = context.read<AppStore>();
    final devices = context.read<Session>().devices;
    final device = _device != null && devices.contains(_device) ? _device : defaultExecutor(devices);
    final project = _project(store);
    final text = _text.text.trim();
    if (text.isEmpty) return;
    if (project == null) return ToastHelper.show(context, title: l10n.newChatPickProject);
    if (device == null) return ToastHelper.show(context, title: l10n.newChatNoDevice);
    setState(() => _sending = true);
    HapticFeedback.mediumImpact();
    await store.newChat(projectId: project.id, runtime: _runtime, device: device, text: text);
    if (!mounted) return;
    if (_text.text.trim() == text) _text.clear();
    setState(() => _sending = false);
    ToastHelper.show(context, title: l10n.newChatSent(device));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = context.watch<AppStore>();
    final project = _project(store);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: AdaptiveField(controller: _text, placeholder: l10n.quickPromptHint(_runtime), maxLines: 4, onSubmitted: (_) => _send()),
          ),
          const SizedBox(width: 6),
          _sending
              ? const Padding(padding: EdgeInsets.all(12), child: Spinner(size: 18))
              : BarIcon(
                  ios: CupertinoIcons.arrow_up_circle_fill,
                  material: Icons.send,
                  tooltip: l10n.quickPromptSend,
                  onPressed: _send,
                ),
        ]),
        Align(
          alignment: Alignment.centerLeft,
          child: TextAction(
            label: project == null ? l10n.newChatNoProjects : l10n.quickPromptIn(project.s('name')),
            onPressed: _projects(store).isEmpty ? null : _pick,
          ),
        ),
      ]),
    );
  }
}
