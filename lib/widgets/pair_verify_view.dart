import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';

import '../theme/tokens.dart';
import 'adaptive.dart';

/// The code check. The six characters are drawn as tiles so they stay readable
/// across a desk, and the countdown says how long the Mac will still accept it.
class PairVerifyView extends StatelessWidget {
  const PairVerifyView({
    required this.host,
    required this.device,
    required this.code,
    required this.remaining,
    required this.total,
    required this.onCancel,
    super.key,
  });

  final String host;
  final String device;
  final String code;
  final Duration remaining;
  final Duration total;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = Tok.of(context);
    final left = remaining.isNegative ? Duration.zero : remaining;
    final fraction = total.inMilliseconds == 0 ? 0.0 : (left.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: t.success)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.pairVerifyConnected(host), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: t.muted)),
                ),
              ],
            ),
            // The check scrolls when the phone is short: a long device name
            // wraps the hint onto more lines than the fixed spacing leaves.
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    Text(l10n.pairVerifyTitle, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text, height: 1.25)),
                    const SizedBox(height: 6),
                    Text(l10n.pairVerifyNote, style: TextStyle(fontSize: 13, color: t.muted, height: 1.45)),
                    const SizedBox(height: 24),
                    Semantics(
                      label: '${l10n.pairCheckCodeLabel}: $code',
                      child: ExcludeSemantics(child: _CodeTiles(code: code)),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      decoration: BoxDecoration(color: t.attention, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.border)),
                      child: Text(
                        l10n.pairVerifyMacShows(device, code),
                        style: TextStyle(fontSize: 12.5, color: t.text, height: 1.45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Spinner(size: 14),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.pairWaiting, style: TextStyle(fontSize: 13, color: t.muted))),
                Text(
                  _clock(left),
                  style: TextStyle(fontSize: 13, color: t.text, fontFamily: monoFamily(context), fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: t.border),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: fraction,
                      child: ColoredBox(color: t.accent),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(child: TextAction(label: l10n.cancelButton, onPressed: onCancel)),
          ],
        ),
      ),
    );
  }

  static String _clock(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}

class _CodeTiles extends StatelessWidget {
  const _CodeTiles({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final t = Tok.of(context);
    final chars = code.split('');
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < chars.length; i++) ...[
          if (i == 3) const SizedBox(width: 10),
          if (i != 0 && i != 3) const SizedBox(width: 6),
          Container(
            width: 34,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(9), border: Border.all(color: t.border)),
            child: Text(
              chars[i],
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.accent, fontFamily: monoFamily(context)),
            ),
          ),
        ],
      ],
    );
  }
}
