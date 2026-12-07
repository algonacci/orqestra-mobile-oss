import 'dart:ui' show DisplayFeatureType;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Material 3 window size classes, from the window's width alone (AL-001).
enum WidthClass { compact, medium, expanded }

WidthClass widthClassFor(double width) => width < 600
    ? WidthClass.compact
    : width < 840
    ? WidthClass.medium
    : WidthClass.expanded;

WidthClass widthClassOf(BuildContext context) =>
    widthClassFor(MediaQuery.sizeOf(context).width);

/// Foldables can have room for two panes before reaching the expanded width.
bool twoPaneOf(BuildContext context) => widthClassOf(context) != WidthClass.compact;

/// Place the divider on a separating hinge so it cannot cover either pane.
class TwoPane extends StatelessWidget {
  const TwoPane({required this.list, required this.detail, super.key});

  final Widget list;
  final Widget detail;


  @override
  Widget build(BuildContext context) {
    final t = Tok.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final screen = MediaQuery.sizeOf(context).width;
        final left = screen - c.maxWidth; // the rail, when there is one
        final hinge = MediaQuery.displayFeaturesOf(context).where(
          (f) =>
              f.type == DisplayFeatureType.hinge &&
              f.bounds.width > 0 &&
              f.bounds.height >= MediaQuery.sizeOf(context).height * .9 &&
              f.bounds.left - left > 280 &&
              f.bounds.right - left < c.maxWidth - 280,
        );
        if (hinge.isNotEmpty) {
          final h = hinge.first.bounds;
          return Row(
            children: [
              SizedBox(width: h.left - left, child: list),
              SizedBox(width: h.width),
              Expanded(child: detail),
            ],
          );
        }
        return Row(
          children: [
            // Give the detail pane more space while keeping the list readable.
            SizedBox(width: (c.maxWidth * .42).clamp(260.0, 360.0), child: list),
            VerticalDivider(width: 1, thickness: .5, color: t.border),
            Expanded(child: detail),
          ],
        );
      },
    );
  }
}

/// What the detail pane shows when nothing is selected.
class PaneEmpty extends StatelessWidget {
  const PaneEmpty(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Tok.of(context);
    return ColoredBox(
      color: t.bg,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: t.muted),
          ),
        ),
      ),
    );
  }
}
