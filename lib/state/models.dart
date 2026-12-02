import 'dart:convert';

/// One synced record (the desktop's records store). Unknown kinds are kept but
/// never shown; a body that does not parse is dropped (OM-012).
class Rec {
  Rec(this.kind, this.id, this.updatedMs, this.body);
  final String kind;
  final String id;
  final int updatedMs;
  final Map<String, dynamic> body;

  String s(String k) => body[k]?.toString() ?? '';
  int i(String k) => (body[k] is num) ? (body[k] as num).toInt() : 0;
  List<String> list(String k) => (body[k] is List) ? (body[k] as List).map((e) => e.toString()).toList() : const [];

  static Rec? parse(Map<String, dynamic> j) {
    final kind = j['kind'], id = j['id'];
    if (kind is! String || id is! String) return null;
    final raw = j['body'];
    Map<String, dynamic>? body;
    if (raw is Map<String, dynamic>) {
      body = raw;
    } else if (raw is String && raw.isNotEmpty) {
      try {
        final v = jsonDecode(raw);
        if (v is Map<String, dynamic>) body = v;
      } catch (_) {}
    }
    if (body == null) return null;
    return Rec(kind, id, (j['updated_ms'] as num?)?.toInt() ?? 0, body);
  }

  Map<String, dynamic> toJson() => {'kind': kind, 'id': id, 'updated_ms': updatedMs, 'body': body};
}

/// What the chat list needs from a chat body, kept so the body is fetched
/// again only when the index says it changed.
class ChatSummary {
  ChatSummary({
    required this.uid,
    required this.updatedMs,
    required this.device,
    this.title = '',
    this.agent = '',
    this.dir = '',
    this.last = '',
    this.running = false,
    this.deleted = false,
    this.loaded = false,
  });

  final String uid;
  int updatedMs;
  String device;
  String title;
  String agent;
  String dir;
  String last;
  bool running;
  bool deleted;
  bool loaded;

  factory ChatSummary.fromJson(Map<String, dynamic> j) => ChatSummary(
        uid: j['uid'] as String,
        updatedMs: (j['updated_ms'] as num?)?.toInt() ?? 0,
        device: j['device']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        agent: j['agent']?.toString() ?? '',
        dir: j['dir']?.toString() ?? '',
        last: j['last']?.toString() ?? '',
        running: j['running'] == true,
        deleted: j['deleted'] == true,
        loaded: j['loaded'] == true,
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'updated_ms': updatedMs,
        'device': device,
        'title': title,
        'agent': agent,
        'dir': dir,
        'last': last,
        'running': running,
        'deleted': deleted,
        'loaded': loaded,
      };

  void fill(Map<String, dynamic> body) {
    title = body['title']?.toString() ?? '';
    agent = body['agent']?.toString() ?? '';
    dir = body['dir']?.toString() ?? '';
    running = body['running'] == true;
    deleted = body['deleted'] == true;
    final msgs = ChatMessage.listFrom(body);
    final shown = msgs.where((m) => m.role == ChatRole.user || m.role == ChatRole.assistant);
    last = shown.isEmpty ? '' : shown.last.text;
    if (last.length > 160) last = '${last.substring(0, 160)}…';
    loaded = true;
  }
}

enum ChatRole { user, assistant, tool, notice, error }

class ChatMessage {
  const ChatMessage(this.role, this.text, this.tool, this.queued);
  final ChatRole role;
  final String text;
  final String tool;
  final bool queued;

  static List<ChatMessage> listFrom(Map<String, dynamic> body) {
    final raw = body['messages'];
    if (raw is! List) return const [];
    return raw.whereType<Map<String, dynamic>>().map((m) {
      final r = (m['role'] as num?)?.toInt() ?? 3;
      return ChatMessage(
        ChatRole.values[r.clamp(0, ChatRole.values.length - 1)],
        m['text']?.toString() ?? '',
        m['tool']?.toString() ?? '',
        m['queued'] == true,
      );
    }).toList();
  }
}

class Approval {
  const Approval(this.id, this.chatUid, this.device, this.tool, this.summary, this.createdMs, this.expiresMs);
  final String id, chatUid, device, tool, summary;
  final int createdMs, expiresMs;

  factory Approval.fromJson(Map<String, dynamic> j) => Approval(
        j['id']?.toString() ?? '',
        j['chat_uid']?.toString() ?? '',
        j['device']?.toString() ?? '',
        j['tool']?.toString() ?? '',
        j['summary']?.toString() ?? '',
        (j['created_ms'] as num?)?.toInt() ?? 0,
        (j['expires_ms'] as num?)?.toInt() ?? 0,
      );
}

/// A message or new-chat request for a desktop (spec mobile-relay).
class Job {
  Job(this.data);
  final Map<String, dynamic> data;

  String get id => data['id']?.toString() ?? '';
  String get kind => data['kind']?.toString() ?? '';
  String get state => data['state']?.toString() ?? 'unsent';
  String get chatUid => data['chat_uid']?.toString() ?? '';
  String get device => data['device']?.toString() ?? '';
  String get text => data['text']?.toString() ?? '';
  String get error => data['error']?.toString() ?? '';
  int get createdMs => (data['created_ms'] as num?)?.toInt() ?? 0;
  int get updatedMs => (data['updated_ms'] as num?)?.toInt() ?? 0;
}
