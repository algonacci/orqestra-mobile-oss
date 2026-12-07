import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// 32 random bytes as 64 lowercase hex chars: the phone's proof that it is the
/// device that claimed the pairing request (SECURITY-v2 §1). The desktop reads
/// it back from the server, so a code derived from it can only match on the
/// phone that actually scanned the QR.
String newPairNonce() {
  final rng = Random.secure();
  final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

final _nonce = RegExp(r'^[a-f0-9]{64}$');

/// True for a nonce this app would send. The server enforces the same shape.
bool isValidPairNonce(String nonce) => _nonce.hasMatch(nonce);

/// The 6-char code the owner compares: upper(hex(sha256(poll_token + ":" +
/// nonce)))[0:6]. Both sides compute it; the server never sends it.
String pairVerificationCode(String pollToken, String nonce) =>
    sha256.convert(utf8.encode('$pollToken:$nonce')).toString().substring(0, 6).toUpperCase();
