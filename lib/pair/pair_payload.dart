import 'package:flutter/foundation.dart';

import '../api/server_url.dart';

/// A decoded `orqestra://pair?v=1&s=…&r=…&p=…` QR payload: where to sign in,
/// which pairing request it is, and the poll token that becomes the device
/// token once the desktop approves.
class PairPayload {
  const PairPayload({required this.serverUrl, required this.requestId, required this.pollToken});

  /// Normalised server base URL, as [normalizeServerUrl] returns it.
  final String serverUrl;
  final String requestId;
  final String pollToken;

  /// Returns null for anything that is not exactly this contract's payload.
  /// Unknown or repeated parameters are refused: a pairing credential should
  /// not carry anything this version does not understand.
  static PairPayload? parse(String raw, {bool debug = kDebugMode}) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'orqestra' || uri.host != 'pair') return null;
    if (uri.hasFragment || uri.userInfo.isNotEmpty) return null;

    final q = uri.queryParametersAll;
    const allowed = {'v', 's', 'r', 'p'};
    if (q.length != allowed.length || !allowed.containsAll(q.keys)) return null;
    for (final values in q.values) {
      if (values.length != 1) return null;
    }

    if (q['v']!.single != '1') return null;
    final server = normalizeServerUrl(q['s']!.single, debug: debug);
    if (server == null) return null;
    final requestId = q['r']!.single;
    final pollToken = q['p']!.single;
    if (!_id.hasMatch(requestId) || !_id.hasMatch(pollToken)) return null;

    return PairPayload(serverUrl: server, requestId: requestId, pollToken: pollToken);
  }

  static final _id = RegExp(r'^[A-Za-z0-9_-]{1,128}$');
}
