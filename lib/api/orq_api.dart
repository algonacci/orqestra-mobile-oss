import 'package:dio/dio.dart';

import '../utils/dio_provider.dart';


/// No server URL is set yet; nothing may go on the network (OSS-006).
class NoServer implements Exception {
  const NoServer();
}

/// The token was revoked or this account may not sync (401/403).
class AccessDenied implements Exception {
  const AccessDenied(this.status);
  final int status;
}

/// The server refused a write because another answer won first (409).
class Conflict implements Exception {
  const Conflict(this.data);
  final Map<String, dynamic> data;
}

class LoginStart {
  const LoginStart(this.requestId, this.pollToken, this.expiresMs);
  final String requestId;
  final String pollToken;
  final int expiresMs;
}

class LoginResult {
  const LoginResult(this.status, {this.token, this.deviceId, this.me});
  final String status; // pending | expired | invalid | ok
  final String? token;
  final String? deviceId;
  final Map<String, dynamic>? me;
}

/// Client for an orqestra-sync server. There is no default host: until
/// [baseUrl] is set every call throws [NoServer] before touching the network.
class OrqApi {
  OrqApi({Dio? dio, String baseUrl = ''}) : _dio = dio ?? createDioClient() {
    _dio.options
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 60)
      ..validateStatus = (_) => true;
    this.baseUrl = baseUrl;
  }

  final Dio _dio;
  String _baseUrl = '';
  String? token;

  String get baseUrl => _baseUrl;
  set baseUrl(String v) {
    _baseUrl = v;
    _dio.options.baseUrl = v;
  }

  bool get hasServer => _baseUrl.isNotEmpty;

  Dio get _d => hasServer ? _dio : throw const NoServer();

  Options get _auth => Options(headers: {'authorization': 'Bearer $token'});

  Map<String, dynamic> _check(Response r) {
    final code = r.statusCode ?? 0;
    final data = r.data is Map<String, dynamic> ? r.data as Map<String, dynamic> : <String, dynamic>{};
    if (code == 401 || code == 403) throw AccessDenied(code);
    if (code == 409) throw Conflict(data);
    if (code < 200 || code >= 300) {
      throw DioException(requestOptions: r.requestOptions, response: r, message: data['error']?.toString() ?? 'HTTP $code');
    }
    return data;
  }

  Future<LoginStart> authStart(String email, String device) async {
    final r = await _d.post('/auth/start', data: {'email': email, 'device': device});
    final d = _check(r);
    return LoginStart(d['request_id'] as String, d['poll_token'] as String, (d['expires_ms'] as num).toInt());
  }

  Future<LoginResult> authPoll(LoginStart s) async {
    final r = await _d.post('/auth/poll', data: {'request_id': s.requestId, 'poll_token': s.pollToken});
    final d = r.data is Map<String, dynamic> ? r.data as Map<String, dynamic> : <String, dynamic>{};
    final status = d['status']?.toString() ?? 'invalid';
    if (status != 'ok') return LoginResult(status);
    return LoginResult(status, token: d['token'] as String, deviceId: d['device_id']?.toString(), me: d);
  }

  /// Takes a pairing request scanned from a desktop's QR. No auth: the poll
  /// token is the proof. [nonce] is this phone's 64-hex secret; the server
  /// stores it so the desktop can show a code only this phone can match.
  /// Returns false when the server says 404 (used, expired or wrong token).
  Future<bool> pairClaim(String requestId, String pollToken, String device, String nonce) async {
    final r = await _d.post('/auth/pair/claim',
        data: {'request_id': requestId, 'poll_token': pollToken, 'device': device, 'nonce': nonce});
    if (r.statusCode == 404) return false;
    final d = _check(r);
    return d['status']?.toString() == 'claimed';
  }

  Future<Map<String, dynamic>> me() async => _check(await _d.get('/v1/me', options: _auth));

  Future<void> logout() async {
    await _d.post('/v1/logout', options: _auth);
  }

  Future<Map<String, dynamic>> records(int since) async =>
      _check(await _d.get('/v1/records', queryParameters: {'since': since}, options: _auth));

  Future<void> pushRecords(String device, List<Map<String, dynamic>> records) async {
    _check(await _d.post('/v1/records', data: {'device': device, 'records': records}, options: _auth));
  }

  Future<Map<String, dynamic>> chats(int since) async =>
      _check(await _d.get('/v1/chats', queryParameters: {'since': since}, options: _auth));

  Future<Map<String, dynamic>> chat(String uid) async =>
      _check(await _d.get('/v1/chats/${Uri.encodeComponent(uid)}', options: _auth));

  Future<List<Map<String, dynamic>>> openApprovals() async {
    final d = _check(await _d.get('/v1/relay/approvals', queryParameters: {'state': 'open'}, options: _auth));
    return ((d['approvals'] as List?) ?? const []).whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> answerApproval(String id, bool allow) async => _check(await _d.post(
        '/v1/relay/approvals/${Uri.encodeComponent(id)}/answer',
        data: {'decision': allow ? 'allow' : 'deny'},
        options: _auth,
      ));

  Future<Map<String, dynamic>> createJob(Map<String, dynamic> job) async =>
      _check(await _d.post('/v1/relay/jobs', data: job, options: _auth));

  Future<Map<String, dynamic>> jobs(int since) async =>
      _check(await _d.get('/v1/relay/jobs', queryParameters: {'since': since}, options: _auth));
}
