import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/orq_api.dart';
import '../constants/app_constants.dart';

/// The signed-in device. The token lives only in Keychain/Keystore (OM-010);
/// the server URL is not secret and lives in shared_preferences (OSS-006).
class Session extends ChangeNotifier {
  Session(this.api, {FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  final OrqApi api;
  final FlutterSecureStorage _storage;

  bool ready = false;
  String? token;
  String deviceId = '';
  String email = '';
  String serverUrl = ''; // empty until the user types one: no default host
  List<String> devices = const []; // names of this account's desktops
  bool revoked = false; // signed out by the server, not by the owner

  bool get signedIn => token != null;

  /// The name this phone signs in and writes records with.
  static String get deviceName {
    final os = Platform.isIOS ? 'ios' : 'android';
    return 'orqestra-mobile-$os';
  }

  Future<void> load() async {
    try {
      serverUrl = (await SharedPreferences.getInstance()).getString(PrefKeys.serverUrl) ?? '';
    } catch (_) {
      serverUrl = '';
    }
    api.baseUrl = serverUrl;
    try {
      token = await _storage.read(key: 'token');
      deviceId = await _storage.read(key: 'device_id') ?? '';
      email = await _storage.read(key: 'email') ?? '';
    } catch (_) {
      token = null;
    }
    if (serverUrl.isEmpty) token = null;
    api.token = token;
    ready = true;
    notifyListeners();
  }

  /// [url] is the server the login ran against; it is kept with the session.
  Future<void> signIn(LoginResult r, String mail, String url) async {
    serverUrl = url;
    api.baseUrl = url;
    await (await SharedPreferences.getInstance()).setString(PrefKeys.serverUrl, url);
    token = r.token;
    deviceId = r.deviceId ?? '';
    email = mail;
    revoked = false;
    api.token = token;
    await _storage.write(key: 'token', value: token);
    await _storage.write(key: 'device_id', value: deviceId);
    await _storage.write(key: 'email', value: email);
    if (r.me != null) setMe(r.me!);
    notifyListeners();
  }

  void setMe(Map<String, dynamic> me) {
    final list = (me['devices'] as List?) ?? const [];
    devices = list
        .whereType<Map<String, dynamic>>()
        .map((d) => d['name']?.toString() ?? '')
        .where((n) => n.isNotEmpty && !n.startsWith('orqestra-mobile'))
        .toSet()
        .toList();
    notifyListeners();
  }

  /// Clears the token; the caller clears the cache (OM-011).
  Future<void> signOut({bool byServer = false}) async {
    if (!byServer && token != null) {
      try {
        await api.logout();
      } catch (_) {}
    }
    token = null;
    api.token = null;
    deviceId = '';
    devices = const [];
    revoked = byServer;
    await _storage.deleteAll();
    notifyListeners();
  }
}
