import 'package:flutter/cupertino.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';

import '../theme/tokens.dart';
import 'adaptive.dart';

/// Why pairing stopped. Every failure ends on the same screen with the same
/// two actions, so the reason only changes the copy and the icon.
enum PairErrorKind { used, denied, timeout, network, cameraPermission, invalid }

class PairErrorView extends StatelessWidget {
  const PairErrorView({
    required this.kind,
    required this.onPrimary,
    required this.onSecondary,
    super.key,
  });

  final PairErrorKind kind;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (title, body) = switch (kind) {
      PairErrorKind.used => (l10n.pairErrUsedTitle, l10n.pairErrUsedBody),
      PairErrorKind.denied => (l10n.pairErrDeniedTitle, l10n.pairErrDeniedBody),
      PairErrorKind.timeout => (l10n.pairErrTimeoutTitle, l10n.pairErrTimeoutBody),
      PairErrorKind.network => (l10n.pairErrNetworkTitle, l10n.pairErrNetworkBody),
      PairErrorKind.cameraPermission => (l10n.pairErrCameraTitle, l10n.pairErrCameraBody),
      PairErrorKind.invalid => (l10n.pairErrInvalidTitle, l10n.pairInvalid),
    };
    final primary = kind == PairErrorKind.cameraPermission ? l10n.pairOpenSettings : l10n.pairScanAgain;

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ResultMark(icon: CupertinoIcons.exclamationmark, tone: _Tone.error),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Tok.of(context).text, height: 1.25),
              ),
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Tok.of(context).muted, height: 1.45),
              ),
              const SizedBox(height: 28),
              PrimaryButton(label: primary, onPressed: onPrimary, minHeight: 48),
              const SizedBox(height: 4),
              Center(child: TextAction(label: l10n.pairBack, onPressed: onSecondary, minHeight: 48)),
            ],
          ),
        ),
      ),
    );
  }
}

class PairSuccessView extends StatelessWidget {
  const PairSuccessView({required this.host, required this.onStart, super.key});

  final String host;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            _ResultMark(icon: CupertinoIcons.checkmark_alt, tone: _Tone.success),
            const SizedBox(height: 18),
            Text(
              l10n.pairSuccessTitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.text, height: 1.25),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.pairSuccessBody(host),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: t.muted, height: 1.45),
            ),
            const Spacer(flex: 2),
            PrimaryButton(label: l10n.pairStart, onPressed: onStart, minHeight: 48),
          ],
        ),
      ),
    );
  }
}

enum _Tone { success, error }

/// The one mark both endings share: a solid disc for the state, a soft ring
/// behind it so the eye lands here first.
class _ResultMark extends StatelessWidget {
  const _ResultMark({required this.icon, required this.tone});

  final IconData icon;
  final _Tone tone;

  @override
  Widget build(BuildContext context) {
    final t = Tok.of(context);
    final fill = tone == _Tone.success ? t.success : t.danger;
    final on = tone == _Tone.success ? t.onSuccess : t.onDanger;
    final reduce = MediaQuery.of(context).disableAnimations;
    return Center(
      child: SizedBox(
        width: 84,
        height: 84,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(width: 84, height: 84, decoration: BoxDecoration(shape: BoxShape.circle, color: fill.withValues(alpha: .14))),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: reduce ? 1 : .6, end: 1),
              duration: reduce ? Duration.zero : const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
                child: Icon(icon, size: 30, color: on),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
