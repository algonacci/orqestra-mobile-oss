import 'package:flutter_test/flutter_test.dart';
import 'package:orqestra_mobile/pair/pair_payload.dart';

const _poll = 'a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90';
const _req = '3f2a1c9e-8b7d-4c6a-9e1f-2b3c4d5e6f70';

String payload({String server = 'https://sync.example.com', String v = '1', String r = _req, String p = _poll}) =>
    'orqestra://pair?v=$v&s=${Uri.encodeComponent(server)}&r=$r&p=$p';

void main() {
  test('a good payload parses', () {
    final p = PairPayload.parse(payload());
    expect(p, isNotNull);
    expect(p!.serverUrl, 'https://sync.example.com');
    expect(p.requestId, _req);
    expect(p.pollToken, _poll);
  });

  test('a trailing slash in the server URL is dropped', () {
    expect(PairPayload.parse(payload(server: 'https://sync.example.com/'))?.serverUrl, 'https://sync.example.com');
  });

  test('another scheme or host is refused', () {
    expect(PairPayload.parse('https://pair?v=1&s=https%3A%2F%2Fsync.example.com&r=$_req&p=$_poll'), isNull);
    expect(PairPayload.parse('orqestra://login?v=1&s=https%3A%2F%2Fsync.example.com&r=$_req&p=$_poll'), isNull);
    expect(PairPayload.parse('orqestra:pair?v=1'), isNull);
    expect(PairPayload.parse('not a url'), isNull);
    expect(PairPayload.parse(''), isNull);
  });

  test('another version is refused', () {
    expect(PairPayload.parse(payload(v: '2')), isNull);
    expect(PairPayload.parse(payload(v: '')), isNull);
  });

  test('http is refused in release and allowed for a LAN host in debug', () {
    expect(PairPayload.parse(payload(server: 'http://192.168.1.10:8787'), debug: false), isNull);
    expect(PairPayload.parse(payload(server: 'http://sync.example.com'), debug: true), isNull);
    expect(PairPayload.parse(payload(server: 'http://192.168.1.10:8787'), debug: true)?.serverUrl, 'http://192.168.1.10:8787');
  });

  test('missing or empty fields are refused', () {
    expect(PairPayload.parse('orqestra://pair?v=1&s=https%3A%2F%2Fsync.example.com&r=$_req'), isNull);
    expect(PairPayload.parse('orqestra://pair?v=1&s=https%3A%2F%2Fsync.example.com&p=$_poll'), isNull);
    expect(PairPayload.parse('orqestra://pair?v=1&r=$_req&p=$_poll'), isNull);
    expect(PairPayload.parse(payload(r: '')), isNull);
    expect(PairPayload.parse(payload(p: '')), isNull);
    expect(PairPayload.parse(payload(server: '')), isNull);
  });

  test('unknown, repeated or unsafe parameters are refused', () {
    expect(PairPayload.parse('${payload()}&x=1'), isNull);
    expect(PairPayload.parse('${payload()}&v=1'), isNull);
    expect(PairPayload.parse(payload(r: 'a b')), isNull);
    expect(PairPayload.parse('${payload()}#frag'), isNull);
  });
}
