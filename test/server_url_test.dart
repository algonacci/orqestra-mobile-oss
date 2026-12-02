import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orqestra_mobile/api/orq_api.dart';
import 'package:orqestra_mobile/api/server_url.dart';
import 'package:orqestra_mobile/state/session.dart';
import 'package:orqestra_mobile/state/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Counts requests instead of sending them.
class _CountingAdapter implements HttpClientAdapter {
  int calls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    calls++;
    return ResponseBody.fromString(jsonEncode({'records': [], 'rev': 0, 'chats': [], 'jobs': [], 'approvals': []}), 200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('no server URL → no request (OSS-006)', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({'token': 'stale', 'email': 'you@example.com'});
    final adapter = _CountingAdapter();
    final api = OrqApi(dio: Dio()..httpClientAdapter = adapter);
    final session = Session(api);
    final store = AppStore(api, session);

    await session.load();
    expect(session.serverUrl, isEmpty);
    expect(session.signedIn, isFalse);
    expect(api.hasServer, isFalse);

    await store.sync();
    session.token = 'forced';
    api.token = 'forced';
    await store.sync();
    await expectLater(api.authStart('you@example.com', 'phone'), throwsA(isA<NoServer>()));
    await expectLater(api.me(), throwsA(isA<NoServer>()));
    expect(adapter.calls, 0);

    api.baseUrl = 'https://sync.example.com';
    await api.me();
    expect(adapter.calls, 1);
  });

  test('server URL validation', () {
    expect(normalizeServerUrl('https://sync.example.com/', debug: false), 'https://sync.example.com');
    expect(normalizeServerUrl('  https://sync.example.com  ', debug: false), 'https://sync.example.com');
    expect(normalizeServerUrl('', debug: true), isNull);
    expect(normalizeServerUrl('sync.example.com', debug: true), isNull);
    expect(normalizeServerUrl('ftp://sync.example.com', debug: true), isNull);
    expect(normalizeServerUrl('http://sync.example.com', debug: true), isNull);
    expect(normalizeServerUrl('http://192.168.1.20:8787', debug: true), 'http://192.168.1.20:8787');
    expect(normalizeServerUrl('http://localhost:8787', debug: true), 'http://localhost:8787');
    expect(normalizeServerUrl('http://localhost:8787', debug: false), isNull);
    expect(normalizeServerUrl('http://172.32.0.1', debug: true), isNull);
  });
}
