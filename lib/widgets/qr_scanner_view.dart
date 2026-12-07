import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';

import '../theme/tokens.dart';

enum ScanPhase { scanning, detected }

/// The camera screen. It stays on the dark palette in both themes because it
/// sits over a live feed; the sheet on top of it uses the app theme.
class QrScannerView extends StatefulWidget {
  const QrScannerView({
    required this.controller,
    required this.phase,
    required this.host,
    required this.onDetect,
    required this.onClose,
    required this.onHelp,
    required this.onCameraError,
    super.key,
  });

  final MobileScannerController controller;
  final ScanPhase phase;

  /// Filled in once a QR is read, for the "contacting" line.
  final String? host;
  final void Function(BarcodeCapture) onDetect;
  final VoidCallback onClose;
  final VoidCallback onHelp;
  final void Function(MobileScannerException) onCameraError;

  @override
  State<QrScannerView> createState() => _QrScannerViewState();
}

class _QrScannerViewState extends State<QrScannerView> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  bool _reportedError = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A breathing frame is guidance, not decoration: it shows the scanner is
    // live. It stops when the system asks for reduced motion.
    if (MediaQuery.of(context).disableAnimations) {
      _pulse.stop();
    } else if (!_pulse.isAnimating && widget.phase == ScanPhase.scanning) {
      _pulse.repeat();
    }
  }

  @override
  void didUpdateWidget(QrScannerView old) {
    super.didUpdateWidget(old);
    if (widget.phase == ScanPhase.detected) {
      _pulse.stop();
    } else if (!MediaQuery.of(context).disableAnimations && !_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _cameraError(MobileScannerException e) {
    if (_reportedError) return;
    _reportedError = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onCameraError(e);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cam = Tok.camera;
    final reduce = MediaQuery.of(context).disableAnimations;
    final detected = widget.phase == ScanPhase.detected;

    return LayoutBuilder(
      builder: (context, box) {
        final size = Size(box.maxWidth, box.maxHeight);
        final window = _windowFor(size);
        return Stack(
          children: [
            Positioned.fill(
              child: MobileScanner(
                controller: widget.controller,
                onDetect: widget.onDetect,
                errorBuilder: (context, error) {
                  _cameraError(error);
                  return ColoredBox(color: cam.bg);
                },
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, _) => TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: detected ? Tok.of(context).success : cam.accent),
                    duration: reduce ? Duration.zero : const Duration(milliseconds: 220),
                    builder: (context, colour, _) => CustomPaint(
                      painter: _ScanOverlayPainter(
                        window: window,
                        bracket: colour ?? cam.accent,
                        progress: _pulse.value,
                        animate: !detected && !reduce,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (detected)
              Positioned(
                left: window.center.dx - 24,
                top: window.center.dy - 24,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduce ? 1 : .5, end: 1),
                  duration: reduce ? Duration.zero : const Duration(milliseconds: 320),
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Tok.of(context).success),
                    child: Icon(CupertinoIcons.checkmark_alt, size: 26, color: Tok.of(context).onSuccess),
                  ),
                ),
              ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                  child: Row(
                    children: [
                      _CamIconButton(icon: CupertinoIcons.xmark, label: l10n.pairClose, onPressed: widget.onClose),
                      Expanded(
                        child: Text(
                          l10n.pairTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cam.text),
                        ),
                      ),
                      _CamIconButton(icon: CupertinoIcons.question, label: l10n.pairHelp, onPressed: widget.onHelp),
                    ],
                  ),
                ),
              ),
            ),
            if (!detected)
              Positioned(
                top: window.bottom + 14,
                left: 0,
                right: 0,
                child: Center(child: _TorchButton(controller: widget.controller)),
              ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: SafeArea(top: false, child: _Sheet(detected: detected, host: widget.host)),
            ),
          ],
        );
      },
    );
  }

  static Rect _windowFor(Size size) {
    final top = size.height * .16;
    final maxBottom = size.height - 244;
    var height = maxBottom - top;
    var width = height / 1.15;
    final cap = math.min(size.width - 64, 320.0);
    if (width > cap) {
      width = cap;
      height = width * 1.15;
    }
    if (height < 150) {
      width = math.min(size.width - 64, 260.0);
      height = width * 1.15;
    }
    return Rect.fromLTWH((size.width - width) / 2, top, width, height);
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.detected, required this.host});

  final bool detected;
  final String? host;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final steps = [l10n.pairStepScan, l10n.pairStepMatch, l10n.pairStepAllow];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.border),
        boxShadow: [BoxShadow(color: Tok.camera.scrim.withValues(alpha: .35), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            detected ? l10n.pairDetected : l10n.pairScanTitle,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text),
          ),
          const SizedBox(height: 4),
          Text(
            detected ? l10n.pairContacting(host ?? '') : l10n.pairScanHint,
            style: TextStyle(fontSize: 12.5, color: t.muted, height: 1.45),
          ),
          if (!detected) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < steps.length; i++)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: t.bg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: t.border),
                    ),
                    child: Text(
                      '${i + 1}  ${steps[i]}',
                      style: TextStyle(fontSize: 12, color: t.text),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TorchButton extends StatelessWidget {
  const _TorchButton({required this.controller});

  final MobileScannerController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<MobileScannerState>(
      valueListenable: controller,
      builder: (context, state, _) {
        final available = state.torchState != TorchState.unavailable;
        final on = state.torchState == TorchState.on;
        return _CamIconButton(
          icon: on ? CupertinoIcons.lightbulb_fill : CupertinoIcons.lightbulb,
          label: on ? l10n.pairTorchOff : l10n.pairTorchOn,
          active: on,
          onPressed: available ? controller.toggleTorch : null,
        );
      },
    );
  }
}

/// A round button that reads on top of a camera feed. 48dp so it is a full
/// touch target on any phone.
class _CamIconButton extends StatelessWidget {
  const _CamIconButton({required this.icon, required this.label, required this.onPressed, this.active = false});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final cam = Tok.camera;
    final enabled = onPressed != null;
    return Semantics(
      label: label,
      button: true,
      enabled: enabled,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Material(
          type: MaterialType.transparency,
          child: InkResponse(
            onTap: onPressed,
            radius: 24,
            customBorder: const CircleBorder(),
            child: Center(
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? cam.accent : cam.surface.withValues(alpha: .82),
                  border: Border.all(color: cam.border),
                ),
                child: Icon(icon, size: 19, color: active ? cam.onAccent : (enabled ? cam.text : cam.muted)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  _ScanOverlayPainter({required this.window, required this.bracket, required this.progress, required this.animate});

  final Rect window;
  final Color bracket;
  final double progress;
  final bool animate;

  @override
  void paint(Canvas canvas, Size size) {
    final dim = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(RRect.fromRectAndRadius(window, const Radius.circular(22)));
    canvas.drawPath(dim, Paint()..color = Tok.camera.scrim.withValues(alpha: .62));

    final breathe = animate ? 1 - .025 * (.5 - .5 * math.cos(2 * math.pi * progress)) : 1.0;
    final frame = Rect.fromCenter(center: window.center, width: window.width * breathe, height: window.height * breathe);

    final stroke = Paint()
      ..color = bracket
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const len = 28.0;
    const rad = 20.0;
    canvas
      ..drawPath(_corner(frame, len, rad, left: true, top: true), stroke)
      ..drawPath(_corner(frame, len, rad, left: false, top: true), stroke)
      ..drawPath(_corner(frame, len, rad, left: true, top: false), stroke)
      ..drawPath(_corner(frame, len, rad, left: false, top: false), stroke);

    if (!animate) return;
    final y = frame.top + 14 + (frame.height - 28) * progress;
    final fade = math.sin(math.pi * progress).clamp(0.0, 1.0);
    final from = Offset(frame.left + 12, y);
    final to = Offset(frame.right - 12, y);
    final line = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [
          bracket.withValues(alpha: 0),
          bracket.withValues(alpha: .9 * fade),
          bracket.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromPoints(from, to.translate(0, 1)));
    canvas.drawLine(from, to, line);
    canvas.drawLine(
      from,
      to,
      Paint()
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = bracket.withValues(alpha: .18 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
  }

  Path _corner(Rect r, double len, double rad, {required bool left, required bool top}) {
    final path = Path();
    if (left && top) {
      path
        ..moveTo(r.left, r.top + len)
        ..lineTo(r.left, r.top + rad)
        ..arcToPoint(Offset(r.left + rad, r.top), radius: Radius.circular(rad))
        ..lineTo(r.left + len, r.top);
    } else if (!left && top) {
      path
        ..moveTo(r.right - len, r.top)
        ..lineTo(r.right - rad, r.top)
        ..arcToPoint(Offset(r.right, r.top + rad), radius: Radius.circular(rad))
        ..lineTo(r.right, r.top + len);
    } else if (left) {
      path
        ..moveTo(r.left, r.bottom - len)
        ..lineTo(r.left, r.bottom - rad)
        ..arcToPoint(Offset(r.left + rad, r.bottom), radius: Radius.circular(rad), clockwise: false)
        ..lineTo(r.left + len, r.bottom);
    } else {
      path
        ..moveTo(r.right - len, r.bottom)
        ..lineTo(r.right - rad, r.bottom)
        ..arcToPoint(Offset(r.right, r.bottom - rad), radius: Radius.circular(rad), clockwise: false)
        ..lineTo(r.right, r.bottom - len);
    }
    return path;
  }

  @override
  bool shouldRepaint(_ScanOverlayPainter old) =>
      old.progress != progress || old.window != window || old.bracket != bracket || old.animate != animate;
}
