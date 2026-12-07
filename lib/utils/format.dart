import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations.dart';

/// "baru saja", "5 mnt", "3 jam", or a date for anything older than a day.
String ago(BuildContext context, int ms) {
  if (ms <= 0) return '';
  final l10n = AppLocalizations.of(context)!;
  final d = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(ms));
  if (d.inMinutes < 1) return l10n.justNow;
  if (d.inHours < 1) return l10n.minutesAgo(d.inMinutes);
  if (d.inDays < 1) return l10n.hoursAgo(d.inHours);
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.MMMd(locale).add_Hm().format(DateTime.fromMillisecondsSinceEpoch(ms));
}

/// The last path element of a working folder, e.g. "orqestra".
String folderName(String dir) {
  final parts = dir.split(RegExp(r'[\\/]')).where((p) => p.isNotEmpty);
  return parts.isEmpty ? dir : parts.last;
}

/// How long something has run, as a clock: "0:42", "12:05", "1:02:03".
String elapsedClock(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final m = (d.inMinutes % 60).toString().padLeft(d.inHours > 0 ? 2 : 1, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return d.inHours > 0 ? '${d.inHours}:$m:$s' : '$m:$s';
}
