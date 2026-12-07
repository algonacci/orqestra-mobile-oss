// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Orqestra';

  @override
  String get pageNotFound => 'Halaman tidak ada. Kembali ke Command Center';

  @override
  String get navCommand => 'Command Center';

  @override
  String get navInbox => 'Inbox';

  @override
  String get navChats => 'Chat';

  @override
  String get settingsLabel => 'Pengaturan';

  @override
  String get pressBackAgain => 'Tekan kembali sekali lagi untuk keluar';

  @override
  String get newChat => 'Chat baru';

  @override
  String get captureTitle => 'Catat cepat';

  @override
  String get captureHint => 'Ide, tugas, atau apa saja untuk ditindaklanjuti';

  @override
  String get captureEntity => 'Entitas';

  @override
  String get captureNoEntity => 'Tanpa entitas';

  @override
  String get captureSaved => 'Tersimpan ke Inbox';

  @override
  String get save => 'Simpan';

  @override
  String get loginSubtitle =>
      'Pekerjaan perusahaan di HP. Masuk dengan email akun Orqestra.';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginEmailInvalid => 'Masukkan email yang valid';

  @override
  String get loginSendLink => 'Kirim link masuk';

  @override
  String get loginSendFailed => 'Link gagal dikirim. Coba lagi sebentar lagi.';

  @override
  String loginCheckEmail(String email) {
    return 'Buka link yang dikirim ke $email';
  }

  @override
  String get loginWaiting => 'Layar ini lanjut sendiri setelah link dibuka.';

  @override
  String get loginExpired => 'Link kedaluwarsa. Kirim yang baru.';

  @override
  String get loginRevoked =>
      'Device ini dikeluarkan atau tidak punya akses. Masuk lagi.';

  @override
  String get languageIndonesian => 'Indonesia';

  @override
  String get languageEnglish => 'Inggris';

  @override
  String get languageIndonesianShort => 'ID';

  @override
  String get languageEnglishShort => 'EN';

  @override
  String get cancelButton => 'Batal';

  @override
  String get justNow => 'baru saja';

  @override
  String minutesAgo(int n) {
    return '$n mnt lalu';
  }

  @override
  String hoursAgo(int n) {
    return '$n jam lalu';
  }

  @override
  String approvalWants(String tool) {
    return 'Minta izin $tool';
  }

  @override
  String get approvalAllowOnce => 'Izinkan sekali';

  @override
  String get approvalDeny => 'Tolak';

  @override
  String get approvalAllowed => 'Diizinkan';

  @override
  String get approvalDenied => 'Ditolak';

  @override
  String get decisionAllow => 'Diizinkan';

  @override
  String get decisionDeny => 'Ditolak';

  @override
  String approvalAlreadyDesktop(String decision) {
    return 'Sudah dijawab di desktop: $decision';
  }

  @override
  String approvalAlreadyMobile(String decision) {
    return 'Sudah dijawab dari HP: $decision';
  }

  @override
  String get approvalExpired => 'Kedaluwarsa; agent sudah tidak menunggu';

  @override
  String get openChat => 'Buka chat';

  @override
  String get errorNetwork => 'Server tidak terjangkau';

  @override
  String get sectionJobs => 'Dikirim dari HP ini';

  @override
  String get sectionRuns => 'Sedang berjalan';

  @override
  String get sectionEntities => 'Entitas';

  @override
  String get emptyRuns => 'Tidak ada agent yang berjalan';

  @override
  String get emptyEntities => 'Belum ada entitas yang tersinkron';

  @override
  String get neverSynced => 'Belum pernah sinkron';

  @override
  String lastSynced(String when) {
    return 'Sinkron $when';
  }

  @override
  String unsentCount(int n) {
    return '$n belum terkirim';
  }

  @override
  String get syncFailed => 'sinkron terakhir gagal';

  @override
  String get jobUnsent => 'Belum terkirim';

  @override
  String jobPending(String device) {
    return 'Menunggu $device';
  }

  @override
  String jobClaimed(String device) {
    return 'Dijalankan di $device';
  }

  @override
  String get jobDone => 'Selesai';

  @override
  String jobFailed(String error) {
    return 'Gagal: $error';
  }

  @override
  String get emptyInbox => 'Inbox kosong';

  @override
  String get inboxRunDone => 'Run selesai';

  @override
  String get inboxRunFailed => 'Run gagal';

  @override
  String get inboxCapture => 'Capture knowledge';

  @override
  String get inboxNote => 'Catatan';

  @override
  String get inboxResolve => 'Selesai';

  @override
  String get inboxResolved => 'Ditandai selesai';

  @override
  String get emptyChats => 'Belum ada chat yang tersinkron';

  @override
  String get untitledChat => 'Chat tanpa judul';

  @override
  String get messageQueued => 'Terkirim; desktop akan menjalankannya';

  @override
  String get showTools => 'Tampilkan output tool';

  @override
  String get hideTools => 'Sembunyikan output tool';

  @override
  String get chatLoadFailed => 'Chat gagal dimuat. Ketuk untuk coba lagi.';

  @override
  String get composerHint => 'Pesan ke agent';

  @override
  String get composerHintBusy => 'Agent sedang jalan; pesanmu menunggu giliran';

  @override
  String get send => 'Kirim';

  @override
  String get newChatProject => 'Project';

  @override
  String get newChatNoProjects =>
      'Belum ada project yang punya folder. Atur di desktop (Project → folder).';

  @override
  String get newChatAgent => 'Agent';

  @override
  String get newChatDevice => 'Jalankan di';

  @override
  String get newChatPrompt => 'Prompt pertama';

  @override
  String get newChatStart => 'Mulai';

  @override
  String get newChatPickProject => 'Pilih project dulu';

  @override
  String get newChatNoDevice => 'Belum ada desktop yang masuk ke akun ini';

  @override
  String newChatSent(String device) {
    return 'Dikirim ke $device';
  }

  @override
  String get accountTitle => 'Akun';

  @override
  String get executorTitle => 'Device eksekusi';

  @override
  String get executorSubtitle =>
      'Chat baru dari HP ini dijalankan di sini. Pilih yang selalu menyala.';

  @override
  String get none => 'Tidak ada';

  @override
  String get signOut => 'Keluar';

  @override
  String get signOutTitle => 'Keluar?';

  @override
  String get signOutMessage =>
      'Token device ini dicabut dan data cache di HP ini dihapus.';

  @override
  String get darkModeTitle => 'Mode gelap';

  @override
  String get languageTitle => 'Bahasa';

  @override
  String get versionTitle => 'Versi';

  @override
  String get connectionOnline => 'Online';

  @override
  String get connectionOffline => 'Offline';

  @override
  String get connectionReconnecting => 'Menyambung ulang…';

  @override
  String get projectNoFolder => 'Tanpa folder';

  @override
  String get statusActive => 'Aktif';

  @override
  String get statusPlanned => 'Rencana';

  @override
  String get statusPaused => 'Jeda';

  @override
  String get statusDone => 'Selesai';

  @override
  String get statusCancelled => 'Batal';

  @override
  String get syncing => 'Menyinkron…';

  @override
  String statusWaiting(int n) {
    return '$n menunggu kamu';
  }

  @override
  String statusInbox(int n) {
    return '$n di Inbox';
  }

  @override
  String statusRunning(int n) {
    return '$n berjalan';
  }

  @override
  String get inboxSwipeHint => 'Geser ke kiri untuk menandai selesai';

  @override
  String get captureEntityPick => 'Tambah entitas';

  @override
  String captureEntityIs(String name) {
    return 'Entitas: $name';
  }

  @override
  String get choose => 'Pilih';

  @override
  String get newChatNoPrompt => 'Tulis prompt pertama';

  @override
  String get newChatPromptHint => 'Agent harus mengerjakan apa?';

  @override
  String get appearanceTitle => 'Tampilan';

  @override
  String get loginServerLabel => 'URL server (https://…)';

  @override
  String get loginServerHint => 'Alamat server orqestra-sync milikmu sendiri.';

  @override
  String get loginServerInvalid => 'Masukkan URL server https:// yang valid';

  @override
  String get serverTitle => 'Server';

  @override
  String get changeServer => 'Ganti server';

  @override
  String get changeServerTitle => 'Ganti server?';

  @override
  String get changeServerMessage =>
      'Kamu keluar dan data cache di HP ini dihapus. Setelah itu isi URL server yang baru.';

  @override
  String get navCommandShort => 'Command';

  @override
  String get inboxSummary => 'Ringkasan pagi';

  @override
  String get chatPaneEmpty => 'Pilih chat di kiri';

  @override
  String get inboxPaneEmpty => 'Pilih item inbox di kiri';

  @override
  String quickPromptHint(String agent) {
    return 'Lempar tugas ke $agent…';
  }

  @override
  String get quickPromptSend => 'Kirim';

  @override
  String quickPromptIn(String project) {
    return 'di $project';
  }

  @override
  String get sectionChats => 'Sesi';

  @override
  String get sectionEvents => 'Event terbaru';

  @override
  String get emptyEvents => 'Belum ada event';

  @override
  String get loginScanQr => 'Pindai QR dari desktop';

  @override
  String get pairTitle => 'Pasangkan desktop';

  @override
  String get pairClose => 'Tutup';

  @override
  String get pairHelp => 'Cara memasangkan';

  @override
  String get pairHelpTitle => 'Memasangkan desktop';

  @override
  String get pairHelpBody =>
      'Pindai QR yang tampil di desktop Orqestra, di Pengaturan → Sync → Pasangkan HP. HP ini membacanya langsung dari layar, tidak lewat galeri.';

  @override
  String get pairTorchOn => 'Nyalakan lampu';

  @override
  String get pairTorchOff => 'Matikan lampu';

  @override
  String get pairScanTitle => 'Arahkan ke QR di Mac';

  @override
  String get pairScanHint =>
      'Di desktop Orqestra buka Pengaturan → Sync → Pasangkan HP.';

  @override
  String get pairStepScan => 'Pindai';

  @override
  String get pairStepMatch => 'Cocokkan kode';

  @override
  String get pairStepAllow => 'Allow';

  @override
  String get pairDetected => 'QR terbaca';

  @override
  String pairContacting(String host) {
    return 'Menghubungi $host…';
  }

  @override
  String pairVerifyConnected(String host) {
    return 'Server · $host';
  }

  @override
  String get pairVerifyTitle => 'Cocokkan kode ini dengan layar Mac';

  @override
  String get pairVerifyNote =>
      'Kode ini khusus untuk HP ini. Kalau beda dengan layar, jangan klik Izinkan.';

  @override
  String pairVerifyMacShows(String device, String code) {
    return 'Di Mac muncul \"$device ingin masuk. Kode cek $code\" dengan tombol Izinkan.';
  }

  @override
  String get pairInvalid => 'Itu bukan kode pairing Orqestra.';

  @override
  String get pairCheckCodeLabel => 'Kode cek';

  @override
  String get pairWaiting => 'Menunggu persetujuan di Mac';

  @override
  String get pairSuccessTitle => 'HP terhubung';

  @override
  String pairSuccessBody(String host) {
    return 'HP ini sekarang bisa kirim prompt dan menjawab izin agent di $host.';
  }

  @override
  String get pairStart => 'Mulai';

  @override
  String get pairScanAgain => 'Pindai lagi';

  @override
  String get pairBack => 'Kembali';

  @override
  String get pairOpenSettings => 'Buka Pengaturan';

  @override
  String get pairErrUsedTitle => 'QR ini sudah dipakai';

  @override
  String get pairErrUsedBody =>
      'Sudah dipindai HP lain, atau sudah kedaluwarsa. Buat QR baru di Mac lalu pindai lagi.';

  @override
  String get pairErrDeniedTitle => 'Ditolak di Mac';

  @override
  String get pairErrDeniedBody =>
      'Desktop menolak HP ini. Pindai QR baru, lalu izinkan di sana.';

  @override
  String get pairErrTimeoutTitle => 'Mac tidak menjawab';

  @override
  String get pairErrTimeoutBody =>
      'Kode kedaluwarsa sebelum desktop mengizinkan. Pindai QR baru.';

  @override
  String get pairErrNetworkTitle => 'Tidak bisa menghubungi server';

  @override
  String get pairErrNetworkBody =>
      'Server tidak menjawab. Periksa alamat di Mac dan koneksi HP ini.';

  @override
  String get pairErrCameraTitle => 'Akses kamera mati';

  @override
  String get pairErrCameraBody =>
      'Orqestra butuh kamera untuk membaca QR. Nyalakan di Pengaturan.';

  @override
  String get pairErrInvalidTitle => 'Bukan QR Orqestra';
}
