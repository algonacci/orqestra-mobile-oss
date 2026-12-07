import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../api/orq_api.dart';
import '../main.dart';
import 'models.dart';
import 'session.dart';

const _uuid = Uuid();

/// Everything the phone shows, cached in one JSON file so the last sync stays
/// readable offline. Writes made offline wait in [_outbox] with IDs made here,
/// so a retry never creates a second item (OM-008).
class AppStore extends ChangeNotifier {
  AppStore(this.api, this.session);

  final OrqApi api;
  final Session session;

  int _rev = 0;
  int _chatsSince = 0;
  int _jobsSince = 0;
  final Map<String, Map<String, Rec>> _records = {};
  final Map<String, ChatSummary> _chats = {};
  final Map<String, Job> _jobs = {};
  List<Approval> approvals = const [];
  final List<Map<String, dynamic>> _outbox = [];
  Set<String> leased = const {};

  /// Kept outside the chat widget so moving between panes preserves drafts.
  final Map<String, String> drafts = {};

  int lastSyncMs = 0;
  bool syncing = false;
  Object? lastError;
  Timer? _timer;
  File? _file;

  // ---- reads ----

  Iterable<Rec> kind(String k) => _records[k]?.values ?? const [];
  Rec? rec(String k, String id) => _records[k]?[id];

  List<Rec> get entities => kind('entity').where((e) => e.i('archived_at') == 0).toList()
    ..sort((a, b) => a.s('name').toLowerCase().compareTo(b.s('name').toLowerCase()));

  List<Rec> get projects => kind('project').where((e) => e.i('archived_at') == 0).toList()
    ..sort((a, b) => a.s('name').toLowerCase().compareTo(b.s('name').toLowerCase()));

  List<Rec> get openInbox {
    final open = kind('inbox').where((e) => e.i('resolved_at') == 0 && e.s('kind') != 'approval').toList()
      ..sort((a, b) => b.i('created_at').compareTo(a.i('created_at')));
    final seen = <String>{};
    final out = [
      for (final e in open)
        if (!_oncePerSession.contains(e.s('kind')) || e.s('session_id').isEmpty || seen.add('${e.s('session_id')}\x00${e.s('kind')}')) e,
    ];
    int byRank(Rec a, Rec b) {
      final r = inboxRank(a.s('kind')).compareTo(inboxRank(b.s('kind')));
      return r != 0 ? r : b.i('created_at').compareTo(a.i('created_at'));
    }

    return out..sort(byRank);
  }

  static const _oncePerSession = {'run_done', 'run_failed', 'capture'};

  List<Rec> get activeRuns => kind('run').where((r) => r.i('ended_at') == 0 && r.s('status') == 'running').toList()
    ..sort((a, b) => b.i('started_at').compareTo(a.i('started_at')));

  List<ChatSummary> get chats => _chats.values.where((c) => !c.deleted).toList()
    ..sort((a, b) => b.updatedMs.compareTo(a.updatedMs));

  ChatSummary? chat(String uid) => _chats[uid];

  List<Job> jobsFor(String chatUid) => _jobs.values.where((j) => j.chatUid == chatUid).toList()
    ..sort((a, b) => a.createdMs.compareTo(b.createdMs));

  List<Job> get openJobs => _jobs.values.where((j) => j.state != 'done' && j.state != 'failed').toList()
    ..sort((a, b) => b.createdMs.compareTo(a.createdMs));

  List<Job> get recentJobs => _jobs.values.toList()..sort((a, b) => b.createdMs.compareTo(a.createdMs));

  int get unsent => _outbox.length;

  // ---- lifecycle ----

  Future<void> load() async {
    try {
      final dir = await getApplicationSupportDirectory();
      _file = File('${dir.path}/cache.json');
      if (!await _file!.exists()) return;
      final j = jsonDecode(await _file!.readAsString()) as Map<String, dynamic>;
      _rev = (j['rev'] as num?)?.toInt() ?? 0;
      _chatsSince = (j['chats_since'] as num?)?.toInt() ?? 0;
      _jobsSince = (j['jobs_since'] as num?)?.toInt() ?? 0;
      lastSyncMs = (j['last_sync_ms'] as num?)?.toInt() ?? 0;
      for (final r in (j['records'] as List? ?? const [])) {
        final rec = r is Map<String, dynamic> ? Rec.parse(r) : null;
        if (rec != null) (_records[rec.kind] ??= {})[rec.id] = rec;
      }
      for (final c in (j['chats'] as List? ?? const [])) {
        final s = ChatSummary.fromJson(c as Map<String, dynamic>);
        _chats[s.uid] = s;
      }
      for (final x in (j['jobs'] as List? ?? const [])) {
        final job = Job(Map<String, dynamic>.from(x as Map));
        _jobs[job.id] = job;
      }
      _outbox.addAll((j['outbox'] as List? ?? const []).map((e) => Map<String, dynamic>.from(e as Map)));
    } catch (e, st) {
      talker?.error('cache load', e, st);
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final f = _file;
    if (f == null) return;
    final j = {
      'rev': _rev,
      'chats_since': _chatsSince,
      'jobs_since': _jobsSince,
      'last_sync_ms': lastSyncMs,
      'records': [for (final m in _records.values) for (final r in m.values) r.toJson()],
      'chats': [for (final c in _chats.values) c.toJson()],
      'jobs': [for (final x in _jobs.values) x.data],
      'outbox': _outbox,
    };
    try {
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(jsonEncode(j));
      await tmp.rename(f.path);
    } catch (e, st) {
      talker?.error('cache save', e, st);
    }
  }

  /// Signed out or refused: nothing of the account stays on the phone (OM-011).
  Future<void> wipe() async {
    stop();
    _rev = 0;
    _chatsSince = 0;
    _jobsSince = 0;
    lastSyncMs = 0;
    _records.clear();
    _chats.clear();
    drafts.clear();
    _jobs.clear();
    _outbox.clear();
    approvals = const [];
    leased = const {};
    try {
      if (_file != null && await _file!.exists()) await _file!.delete();
    } catch (_) {}
    notifyListeners();
  }

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => sync());
    sync();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  // ---- sync ----

  Map<String, dynamic>? _demoChat;

  /// Synthetic content for lib/dev/demo.dart; sync stays off.
  void demo({
    required List<Rec> records,
    required List<ChatSummary> chats,
    required List<Approval> approvals,
    required List<Job> jobs,
    required Map<String, dynamic> chatBody,
  }) {
    for (final r in records) {
      (_records[r.kind] ??= {})[r.id] = r;
    }
    for (final c in chats) {
      _chats[c.uid] = c;
    }
    for (final j in jobs) {
      _jobs[j.id] = j;
    }
    this.approvals = approvals;
    _demoChat = chatBody;
    lastSyncMs = DateTime.now().millisecondsSinceEpoch;
  }

  Future<void> sync() async {
    if (_demoChat != null) return;
    if (syncing || !session.signedIn || !api.hasServer) return;
    syncing = true;
    lastError = null;
    notifyListeners();
    try {
      await _flush();
      await _pullRecords();
      await _pullChats();
      try {
        await _pullRelay();
      } on AccessDenied {
        rethrow;
      } catch (e) {
        // Records and chats stay usable when only the relay is unreachable.
        lastError = e;
      }
      try {
        session.setMe(await api.me());
      } catch (e) {
        if (e is AccessDenied) rethrow;
      }
      lastSyncMs = DateTime.now().millisecondsSinceEpoch;
      await _save();
    } on AccessDenied {
      await session.signOut(byServer: true);
      await wipe();
    } catch (e, st) {
      lastError = e;
      talker?.error('sync', e, st);
    } finally {
      syncing = false;
      notifyListeners();
    }
  }

  Future<void> _pullRecords() async {
    for (var page = 0; page < 40; page++) {
      final d = await api.records(_rev);
      for (final r in (d['records'] as List? ?? const [])) {
        if (r is! Map<String, dynamic>) continue;
        if (r['deleted'] == true) {
          _records[r['kind']]?.remove(r['id']);
          continue;
        }
        final rec = Rec.parse(r);
        if (rec != null) (_records[rec.kind] ??= {})[rec.id] = rec;
      }
      _rev = (d['rev'] as num?)?.toInt() ?? _rev;
      if (d['more'] != true) break;
    }
  }

  Future<void> _pullChats() async {
    final d = await api.chats(_chatsSince);
    for (final c in (d['chats'] as List? ?? const [])) {
      if (c is! Map<String, dynamic>) continue;
      final uid = c['uid'] as String;
      final updated = (c['updated_ms'] as num?)?.toInt() ?? 0;
      final s = _chats[uid] ??= ChatSummary(uid: uid, updatedMs: updated, device: '');
      if (updated != s.updatedMs) s.loaded = false;
      s.updatedMs = updated;
      s.device = c['device']?.toString() ?? s.device;
      if (updated > _chatsSince) _chatsSince = updated;
    }
    leased = {
      for (final l in (d['leases'] as List? ?? const []))
        if (l is Map<String, dynamic>) l['uid'].toString()
    };
    // Titles live only in chat bodies: fetch the newest ones that changed.
    final stale = chats.where((c) => !c.loaded).take(25).toList();
    for (final s in stale) {
      try {
        s.fill(await api.chat(s.uid));
      } on AccessDenied {
        rethrow;
      } catch (_) {}
    }
  }

  Future<void> _pullRelay() async {
    approvals = (await api.openApprovals()).map(Approval.fromJson).toList();
    final d = await api.jobs(_jobsSince);
    for (final j in (d['jobs'] as List? ?? const [])) {
      if (j is! Map<String, dynamic>) continue;
      final job = Job(Map<String, dynamic>.from(j));
      _jobs[job.id] = job;
      if (job.updatedMs > _jobsSince) _jobsSince = job.updatedMs;
    }
  }

  Future<void> _flush() async {
    while (_outbox.isNotEmpty) {
      final item = _outbox.first;
      try {
        switch (item['type']) {
          case 'records':
            await api.pushRecords(Session.deviceName, [Map<String, dynamic>.from(item['record'] as Map)]);
          case 'job':
            final res = await api.createJob(Map<String, dynamic>.from(item['job'] as Map));
            final j = res['job'];
            if (j is Map<String, dynamic>) _jobs[j['id'].toString()] = Job(Map<String, dynamic>.from(j));
        }
      } on DioException catch (e) {
        // A refused write (400/413) would block every later one; drop it and
        // show it as failed instead. Network errors keep it queued.
        final code = e.response?.statusCode ?? 0;
        if (code < 400 || code >= 500 || code == 404) rethrow;
        final id = (item['job'] as Map?)?['id']?.toString();
        if (id != null && _jobs[id] != null) {
          _jobs[id] = Job({..._jobs[id]!.data, 'state': 'failed', 'error': e.message ?? 'HTTP $code'});
        }
      }
      _outbox.removeAt(0);
    }
  }

  Future<void> _enqueue(Map<String, dynamic> item) async {
    _outbox.add(item);
    await _save();
    notifyListeners();
    unawaited(sync());
  }

  /// Loads a full chat body for the chat screen.
  Future<Map<String, dynamic>> loadChat(String uid) async {
    if (_demoChat != null) return _demoChat!;
    final body = await api.chat(uid);
    _chats[uid]?.fill(body);
    notifyListeners();
    return body;
  }

  // ---- writes ----

  Future<void> _putInbox(Rec item, Map<String, dynamic> body) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rec = Rec('inbox', item.id, now, body);
    (_records['inbox'] ??= {})[item.id] = rec;
    await _enqueue({
      'type': 'records',
      'record': {'kind': 'inbox', 'id': item.id, 'updated_ms': now, 'deleted': false, 'body': jsonEncode(body)},
    });
  }

  /// Only read/resolved change on items the phone did not make (OM-009).
  Future<void> markRead(Rec item) async {
    if (item.i('read_at') != 0) return;
    await _putInbox(item, {...item.body, 'read_at': DateTime.now().millisecondsSinceEpoch});
  }

  Future<void> resolve(Rec item) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _putInbox(item, {
      ...item.body,
      'read_at': item.i('read_at') == 0 ? now : item.i('read_at'),
      'resolved_at': now,
    });
  }

  Future<void> capture(String text, {String entityId = ''}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final line = text.trim().split('\n').first;
    final body = {
      'kind': 'note',
      'subject_kind': entityId.isEmpty ? 'mobile' : 'entity',
      'subject_id': entityId,
      'session_id': '',
      'title': line.length > 120 ? '${line.substring(0, 120)}…' : line,
      'body': text.trim(),
      'created_at': now,
    };
    await _putInbox(Rec('inbox', _uuid.v4(), now, body), body);
  }

  /// Answers go straight to the server: a stale answer must fail visibly, not
  /// wait in the outbox (OM-002, OM-003). Returns the server's final state on
  /// a conflict.
  Future<Map<String, dynamic>?> answer(Approval a, bool allow) async {
    try {
      await api.answerApproval(a.id, allow);
      approvals = approvals.where((x) => x.id != a.id).toList();
      notifyListeners();
      return null;
    } on Conflict catch (c) {
      approvals = approvals.where((x) => x.id != a.id).toList();
      notifyListeners();
      return c.data;
    }
  }

  Future<void> sendMessage(String chatUid, String text) => _job({'kind': 'message', 'chat_uid': chatUid, 'text': text});

  Future<void> newChat({required String projectId, required String runtime, required String device, required String text}) =>
      _job({'kind': 'new_chat', 'project_id': projectId, 'runtime': runtime, 'device': device, 'text': text});

  Future<void> _job(Map<String, dynamic> fields) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final job = {'id': _uuid.v4(), ...fields};
    _jobs[job['id'] as String] = Job({...job, 'state': 'unsent', 'created_ms': now, 'updated_ms': now});
    await _enqueue({'type': 'job', 'job': job});
  }
}

/// What went wrong comes before what only informs.
int inboxRank(String kind) => switch (kind) {
      'run_failed' || 'proactive_failed' || 'proactive_limit' || 'deal_send' => 0,
      'capture_review' => 1,
      _ => 2,
    };
