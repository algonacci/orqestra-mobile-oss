import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';

import '../api/orq_api.dart';
import '../api/server_url.dart';
import '../providers/theme_manager.dart';
import '../screens/qr_scan_screen.dart';
import '../state/session.dart';
import '../state/store.dart';
import '../theme/tokens.dart';
import '../widgets/adaptive.dart';

/// Email-link sign-in against the server URL the user types (no default
/// host, OSS-006): the phone polls until the link in the email is opened.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _server = TextEditingController();
  String _url = '';
  LoginStart? _pending;
  Timer? _poll;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _server.text = context.read<Session>().serverUrl;
  }

  @override
  void dispose() {
    _poll?.cancel();
    _email.dispose();
    _server.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final l10n = AppLocalizations.of(context)!;
    final url = normalizeServerUrl(_server.text);
    if (url == null) {
      setState(() => _error = l10n.loginServerInvalid);
      return;
    }
    final email = _email.text.trim().toLowerCase();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      setState(() => _error = l10n.loginEmailInvalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final api = context.read<Session>().api;
    _url = url;
    api.baseUrl = url;
    try {
      final s = await api.authStart(email, Session.deviceName);
      if (!mounted) return;
      setState(() => _pending = s);
      _poll?.cancel();
      _poll = Timer.periodic(const Duration(seconds: 3), (_) => _check(email));
    } catch (_) {
      if (mounted) setState(() => _error = l10n.loginSendFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The QR flow signs in on its own; the router moves on when the session
  /// becomes signed in, so this only has to show the scanner.
  void _scanQr() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QrScanScreen()));
  }

  Future<void> _check(String email) async {
    final s = _pending;
    if (s == null) return;
    final l10n = AppLocalizations.of(context)!;
    final session = context.read<Session>();
    final store = context.read<AppStore>();
    try {
      final r = await session.api.authPoll(s);
      if (!mounted) return;
      switch (r.status) {
        case 'ok':
          _poll?.cancel();
          await store.wipe();
          await store.load();
          await session.signIn(r, email, _url);
        case 'pending':
          break;
        default:
          _poll?.cancel();
          setState(() {
            _pending = null;
            _error = l10n.loginExpired;
          });
      }
    } catch (_) {
      // Network blips while waiting are retried on the next tick.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final themeManager = context.watch<ThemeManager>();
    final revoked = context.select<Session, bool>((s) => s.revoked);

    final body = SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset('assets/launcher/icon.png', width: 56, height: 56),
                  ),
                ),
                const SizedBox(height: 20),
                Text(l10n.appTitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: t.text, letterSpacing: -.5)),
                const SizedBox(height: 6),
                Text(l10n.loginSubtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: t.muted, height: 1.35)),
                const SizedBox(height: 28),
                if (revoked && _pending == null) ...[
                  Text(l10n.loginRevoked, textAlign: TextAlign.center, style: TextStyle(color: t.danger, fontSize: 14)),
                  const SizedBox(height: 16),
                ],
                if (_pending == null) ...[
                  AdaptiveField(
                    controller: _server,
                    placeholder: l10n.loginServerLabel,
                    keyboardType: TextInputType.url,
                    enabled: !_busy,
                  ),
                  const SizedBox(height: 6),
                  Text(l10n.loginServerHint, style: TextStyle(fontSize: 13, color: t.muted)),
                  const SizedBox(height: 12),
                  AdaptiveField(
                    controller: _email,
                    placeholder: l10n.loginEmailLabel,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    enabled: !_busy,
                    onSubmitted: (_) => _start(),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, child: PrimaryButton(label: l10n.loginSendLink, busy: _busy, onPressed: _start)),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: TextAction(label: l10n.loginScanQr, onPressed: _busy ? null : _scanQr),
                  ),
                ] else ...[
                  Text(l10n.loginCheckEmail(_email.text.trim()), textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: t.text)),
                  const SizedBox(height: 6),
                  Text(l10n.loginWaiting, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: t.muted)),
                  const SizedBox(height: 20),
                  const Center(child: Spinner(size: 22)),
                  const SizedBox(height: 12),
                  Center(
                    child: TextAction(
                      label: l10n.cancelButton,
                      onPressed: () {
                        _poll?.cancel();
                        setState(() => _pending = null);
                      },
                    ),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: t.danger)),
                ],
                const SizedBox(height: 40),
                Center(
                  child: Segmented<String>(
                    values: const ['id', 'en'],
                    labels: [l10n.languageIndonesian, l10n.languageEnglish],
                    selected: themeManager.locale.languageCode,
                    onChanged: (v) => themeManager.setLocale(Locale(v)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return isIOS(context)
        ? CupertinoPageScaffold(backgroundColor: t.bg, child: Material(type: MaterialType.transparency, child: body))
        : Scaffold(body: body);
  }
}
