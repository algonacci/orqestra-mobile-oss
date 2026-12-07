import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orqestra_mobile/api/orq_api.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations_en.dart';
import 'package:orqestra_mobile/l10n/gen/app_localizations_id.dart';
import 'package:orqestra_mobile/pair/pair_nonce.dart';

const _poll = 'abc';
final _zeroNonce = '0' * 64;

/// Answers every request with one fixed status/body, so a claim can be tested
/// without a server.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    last = options;
    return ResponseBody.fromString(_json(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

String _json(Object v) => const JsonEncoder().convert(v);

OrqApi _apiWith(_FakeAdapter adapter) {
  final dio = Dio(BaseOptions(validateStatus: (_) => true, baseUrl: 'https://sync.example.com'))
    ..httpClientAdapter = adapter;
  return OrqApi(dio: dio, baseUrl: 'https://sync.example.com');
}

void main() {
  test('a nonce is 64 lowercase hex chars and differs every time', () {
    final a = newPairNonce();
    final b = newPairNonce();
    expect(a, matches(RegExp(r'^[a-f0-9]{64}$')));
    expect(b, matches(RegExp(r'^[a-f0-9]{64}$')));
    expect(a, isNot(b));
    expect(isValidPairNonce(a), isTrue);
  });

  test('the code is upper(hex(sha256(poll_token + ":" + nonce)))[0:6]', () {
    // sha256("abc:" + 64 zero chars) = c95b16…
    expect(pairVerificationCode(_poll, _zeroNonce), 'C95B16');
    expect(pairVerificationCode(_poll, _zeroNonce), hasLength(6));
  });

  test('a different nonce gives a different code', () {
    expect(pairVerificationCode(_poll, 'f' * 64), isNot(pairVerificationCode(_poll, _zeroNonce)));
  });

  test('the claim sends the nonce and returns true when claimed', () async {
    final adapter = _FakeAdapter(200, {'status': 'claimed'});
    final api = _apiWith(adapter);
    expect(await api.pairClaim('r1', _poll, 'phone', _zeroNonce), isTrue);
    expect(adapter.last!.path, '/auth/pair/claim');
    expect((adapter.last!.data as Map)['nonce'], _zeroNonce);
  });

  test('a 404 claim reports false instead of throwing', () async {
    final adapter = _FakeAdapter(404, {'status': 'invalid'});
    final api = _apiWith(adapter);
    expect(await api.pairClaim('r1', _poll, 'phone', _zeroNonce), isFalse);
  });

  test('the 404 copy says the QR was used or expired, in EN and ID', () {
    expect(AppLocalizationsEn().pairErrUsedTitle, contains('already used'));
    expect(AppLocalizationsEn().pairErrUsedBody, contains('expired'));
    expect(AppLocalizationsId().pairErrUsedTitle, contains('sudah dipakai'));
    expect(AppLocalizationsId().pairErrUsedBody, contains('kedaluwarsa'));
  });
}
