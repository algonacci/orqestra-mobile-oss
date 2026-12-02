import 'package:flutter/foundation.dart';

/// Normalises a server URL typed by the user, or returns null when it may not
/// be used. https only; plain http is allowed for localhost and private LAN
/// addresses in debug builds, so a `wrangler dev` server can be reached.
String? normalizeServerUrl(String input, {bool debug = kDebugMode}) {
  var s = input.trim();
  if (s.isEmpty) return null;
  final uri = Uri.tryParse(s);
  if (uri == null || uri.host.isEmpty || uri.hasQuery || uri.hasFragment || uri.userInfo.isNotEmpty) return null;
  if (uri.scheme == 'http') {
    if (!debug || !isLocalHost(uri.host)) return null;
  } else if (uri.scheme != 'https') {
    return null;
  }
  while (s.endsWith('/')) {
    s = s.substring(0, s.length - 1);
  }
  return s;
}

bool isLocalHost(String host) {
  final h = host.toLowerCase();
  if (h == 'localhost' || h == '127.0.0.1' || h == '::1' || h == '[::1]' || h.endsWith('.local') || h == '10.0.2.2') return true;
  final p = h.split('.').map(int.tryParse).toList();
  if (p.length != 4 || p.any((x) => x == null)) return false;
  final a = p[0]!, b = p[1]!;
  return a == 10 || (a == 192 && b == 168) || (a == 172 && b >= 16 && b <= 31);
}
