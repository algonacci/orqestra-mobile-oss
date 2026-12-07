import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';
import 'package:provider/provider.dart';

import '../api/orq_api.dart';
import '../pair/pair_nonce.dart';
import '../pair/pair_payload.dart';
import '../state/session.dart';
import '../state/store.dart';
import '../theme/tokens.dart';
import '../utils/app_settings.dart';
import '../widgets/pair_result_view.dart';
import '../widgets/pair_verify_view.dart';
import '../widgets/qr_scanner_view.dart';

/// Pairs this phone with a signed-in desktop by scanning the desktop's QR:
/// claim the request, show the check code the owner compares, then poll until
/// the desktop allows it. The session is stored exactly as the email flow does.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

enum _Step { scan, claim, wait, done, failed }

class _QrScanScreenState extends State<QrScanScreen> {
  static const _pollEvery = Duration(seconds: 2);
  static const _maxWait = Duration(seconds: 130);

  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode], detectionSpeed: DetectionSpeed.noDuplicates);
  _Step _step = _Step.scan;
  PairErrorKind? _error;
  bool _cameraDenied = false;
  PairPayload? _payload;
  String? _nonce;
  Timer? _poll;
  Timer? _tick;
  DateTime? _started;
  DateTime _now = DateTime.now();

  @override
  void dispose() {
    _poll?.cancel();
    _tick?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String get _host => Uri.tryParse(_payload?.serverUrl ?? '')?.host ?? _payload?.serverUrl ?? '';

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_step != _Step.scan) return;
    final raw = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
    if (raw == null) return;
    final payload = PairPayload.parse(raw);
    if (payload == null) {
      setState(() {
        _step = _Step.failed;
        _error = PairErrorKind.invalid;
      });
      return;
    }
    await _controller.stop();
    if (!mounted) return;
    HapticFeedback.lightImpact();
    final nonce = newPairNonce();
    setState(() {
      _payload = payload;
      _nonce = nonce;
      _error = null;
      _step = _Step.claim;
    });

    final session = context.read<Session>();
    session.api.baseUrl = payload.serverUrl;
    try {
      final claimed = await session.api.pairClaim(payload.requestId, payload.pollToken, Session.deviceName, nonce);
      if (!mounted) return;
      if (!claimed) {
        _fail(PairErrorKind.used);
        return;
      }
      setState(() => _step = _Step.wait);
      _started = DateTime.now();
      _tick?.cancel();
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _now = DateTime.now());
      });
      _poll?.cancel();
      _poll = Timer.periodic(_pollEvery, (_) => _check());
    } catch (_) {
      if (mounted) _fail(PairErrorKind.network);
    }
  }

  Future<void> _check() async {
    final payload = _payload;
    if (payload == null) return;
    final started = _started;
    if (started != null && DateTime.now().difference(started) > _maxWait) {
      _fail(PairErrorKind.timeout);
      return;
    }
    final session = context.read<Session>();
    final store = context.read<AppStore>();
    try {
      final r = await session.api.authPoll(LoginStart(payload.requestId, payload.pollToken, 0));
      if (!mounted) return;
      switch (r.status) {
        case 'ok':
          _poll?.cancel();
          _tick?.cancel();
          final mail = (r.me?['user'] as Map?)?['email']?.toString() ?? '';
          await store.wipe();
          await store.load();
          await session.signIn(r, mail, payload.serverUrl);
          if (mounted) setState(() => _step = _Step.done);
        case 'pending':
          break;
        case 'denied':
          _fail(PairErrorKind.denied);
        default:
          _fail(PairErrorKind.timeout);
      }
    } catch (_) {
      // Network blips while waiting are retried on the next tick.
    }
  }

  void _fail(PairErrorKind kind) {
    _poll?.cancel();
    _tick?.cancel();
    if (!mounted) return;
    setState(() {
      _step = _Step.failed;
      _error = kind;
    });
  }

  Future<void> _rescan() async {
    _poll?.cancel();
    _tick?.cancel();
    setState(() {
      _payload = null;
      _nonce = null;
      _error = null;
      _cameraDenied = false;
      _step = _Step.scan;
    });
    try {
      if (!_controller.value.isRunning) await _controller.start();
    } on MobileScannerException {
      // The error builder reports a refused camera on its own.
    }
  }

  void _close() => Navigator.of(context).maybePop();

  void _onCameraError(MobileScannerException e) {
    if (e.errorCode == MobileScannerErrorCode.permissionDenied && !_cameraDenied) {
      setState(() => _cameraDenied = true);
    }
  }

  void _openSettings() => openAppSettings();

  /// The router already moved to Home when the session became signed in; this
  /// only takes the scanner off the top of the stack.
  void _start() => Navigator.of(context).popUntil((route) => route.isFirst);

  Future<void> _help() async {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final steps = [l10n.pairStepScan, l10n.pairStepMatch, l10n.pairStepAllow];
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: t.surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.pairHelpTitle, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: t.text)),
              const SizedBox(height: 8),
              Text(l10n.pairHelpBody, style: TextStyle(fontSize: 14, color: t.muted, height: 1.45)),
              const SizedBox(height: 12),
              Text(
                [for (var i = 0; i < steps.length; i++) '${i + 1}  ${steps[i]}'].join('   ·   '),
                style: TextStyle(fontSize: 12.5, color: t.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Tok.of(context);
    final payload = _payload;
    final nonce = _nonce;
    final code = payload != null && nonce != null ? pairVerificationCode(payload.pollToken, nonce) : '';
    final started = _started;
    final elapsed = started == null ? Duration.zero : _now.difference(started);
    final remaining = _maxWait - elapsed;

    final Widget body;
    if (_cameraDenied) {
      body = PairErrorView(kind: PairErrorKind.cameraPermission, onPrimary: _openSettings, onSecondary: _close);
    } else {
      body = switch (_step) {
        _Step.scan || _Step.claim => QrScannerView(
            controller: _controller,
            phase: _step == _Step.claim ? ScanPhase.detected : ScanPhase.scanning,
            host: _step == _Step.claim ? _host : null,
            onDetect: _onDetect,
            onClose: _close,
            onHelp: _help,
            onCameraError: _onCameraError,
          ),
        _Step.wait => PairVerifyView(
            host: _host,
            device: Session.deviceName,
            code: code,
            remaining: remaining,
            total: _maxWait,
            onCancel: _rescan,
          ),
        _Step.done => PairSuccessView(host: _host, onStart: _start),
        _Step.failed => PairErrorView(kind: _error ?? PairErrorKind.network, onPrimary: _rescan, onSecondary: _close),
      };
    }

    final content = ColoredBox(color: t.bg, child: Material(type: MaterialType.transparency, child: body));
    return isIOS(context) ? CupertinoPageScaffold(backgroundColor: t.bg, child: content) : Scaffold(backgroundColor: t.bg, body: content);
  }
}
