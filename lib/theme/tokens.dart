import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Orqestra desktop palette: warm paper, brown accent, gold mark, ink dark.
class Tok {
  const Tok._(this.dark);
  final bool dark;

  static Tok of(BuildContext context) => Tok._(Theme.of(context).brightness == Brightness.dark);

  /// The scanner draws over a live camera feed, where a light frame washes out
  /// against a bright screen. Its chrome stays on the dark palette in both
  /// themes; sheets on top of it still follow the app theme.
  static const Tok camera = Tok._(true);

  Color get bg => dark ? const Color(0xFF1E1F27) : const Color(0xFFF8F7F4);
  Color get surface => dark ? const Color(0xFF272934) : const Color(0xFFFFFFFF);
  Color get border => dark ? const Color(0xFF363847) : const Color(0xFFE7E3DA);
  Color get text => dark ? const Color(0xFFEDEAE3) : const Color(0xFF1D1B18);
  Color get muted => dark ? const Color(0xFF9A968E) : const Color(0xFF6B655D);
  Color get accent => dark ? const Color(0xFFD9B87A) : const Color(0xFF9C6322);
  Color get onAccent => dark ? const Color(0xFF1E1F27) : const Color(0xFFFFFFFF);
  Color get gold => const Color(0xFFD9B87A);
  Color get danger => dark ? const Color(0xFFFF8A80) : const Color(0xFFB3261E);
  Color get onDanger => dark ? const Color(0xFF2A120E) : const Color(0xFFFFFFFF);
  Color get success => dark ? const Color(0xFF5FBF8A) : const Color(0xFF1B7A4B);
  Color get onSuccess => dark ? const Color(0xFF10251A) : const Color(0xFFFFFFFF);
  /// Camera dim around the scan window, same in both themes.
  Color get scrim => const Color(0xFF0A0A0E);

  Color get attention => dark ? const Color(0xFF3A3326) : const Color(0xFFFBF3E4);
  Color get userBubble => dark ? const Color(0xFF3A3326) : const Color(0xFFF1E6D3);
}

bool isIOS(BuildContext context) => Theme.of(context).platform == TargetPlatform.iOS;

String monoFamily(BuildContext context) => isIOS(context) ? 'Menlo' : 'monospace';

ThemeData buildTheme(Brightness b) {
  final t = Tok._(b == Brightness.dark);
  final scheme = ColorScheme.fromSeed(seedColor: t.accent, brightness: b).copyWith(
    primary: t.accent,
    onPrimary: t.onAccent,
    surface: t.surface,
    onSurface: t.text,
    onSurfaceVariant: t.muted,
    outlineVariant: t.border,
    error: t.danger,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.bg,
    dividerColor: t.border,
    dividerTheme: DividerThemeData(color: t.border, space: 1, thickness: 1),
    appBarTheme: AppBarTheme(backgroundColor: t.bg, foregroundColor: t.text, elevation: 0, scrolledUnderElevation: 0),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: t.bg, indicatorColor: t.attention),
    cupertinoOverrideTheme: CupertinoThemeData(
      brightness: b,
      primaryColor: t.accent,
      scaffoldBackgroundColor: t.bg,
      barBackgroundColor: t.bg.withValues(alpha: .92),
    ),
  );
}
