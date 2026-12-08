import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Bahasa yang didukung aplikasi.
enum AppLanguage {
  id('id', 'ID', 'Bahasa Indonesia'),
  en('en', 'US', 'English');

  const AppLanguage(this.code, this.country, this.nativeName);

  final String code;
  final String country;

  /// Nama bahasa dalam bahasa itu sendiri (tidak ikut diterjemahkan).
  final String nativeName;

  Locale get locale => Locale(code, country);

  /// Locale untuk `intl` (format tanggal).
  String get dateLocale => '${code}_$country';

  static AppLanguage fromCode(String? code) =>
      AppLanguage.values.firstWhere((l) => l.code == code, orElse: () => AppLanguage.id);
}

/// Semua teks antarmuka dalam dua bahasa.
///
/// Widget memakai `context.s` (ikut berganti saat bahasa diubah); kode non-UI
/// (validasi, format tanggal, notifikasi) memakai [S.current].
class S {
  const S._(this.lang);

  static const id = S._(AppLanguage.id);
  static const en = S._(AppLanguage.en);

  static S of(AppLanguage l) => l == AppLanguage.en ? en : id;

  /// Bahasa aktif untuk kode di luar widget. Diperbarui oleh [SDelegate].
  static S current = id;

  final AppLanguage lang;

  bool get _en => lang == AppLanguage.en;
  String _t(String id, String en) => _en ? en : id;

  String get dateLocale => lang.dateLocale;

  // ---------- Umum ----------
  String get save => _t('Simpan', 'Save');
  String get cancel => _t('Batal', 'Cancel');
  String get delete => _t('Hapus', 'Delete');
  String get edit => _t('Ubah', 'Edit');
  String get back => _t('Kembali', 'Back');
  String get retry => _t('Coba lagi', 'Try again');
  String get saveFailed => _t('Gagal menyimpan. Coba lagi.', 'Failed to save. Try again.');
  String get deleteFailed => _t('Gagal menghapus. Coba lagi.', 'Failed to delete. Try again.');
  String get loadFailed => _t('Gagal memuat data.', 'Failed to load data.');
  String get loadFailedHint =>
      _t('Periksa koneksi internetmu, lalu coba lagi.', 'Check your internet connection, then try again.');
  String get required => _t('Wajib diisi', 'Required');
  String maxChars(int max) => _t('Maksimal $max karakter', 'Maximum $max characters');
  String get optional => _t('Opsional', 'Optional');
  String get all => _t('Semua', 'All');
  String get course => _t('Mata kuliah', 'Course');
  String get courses => _t('Mata Kuliah', 'Courses');
  String get chooseCourse => _t('Pilih mata kuliah', 'Choose a course');
  String get manageCourses => _t('Atur & absensi', 'Manage & attendance');
  String get addNewCourse => _t('Tambah mata kuliah baru', 'Add a new course');
  String get allCourses => _t('Semua mata kuliah', 'All courses');
  String get search => _t('Cari', 'Search');
  String get color => _t('Warna', 'Color');

  List<String> get dayNames => _en
      ? const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
      : const ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

  List<String> get dayShort =>
      _en ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'] : const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  // ---------- Navigasi ----------
  String get navTasks => _t('Tugas', 'Tasks');
  String get navCalendar => _t('Kalender', 'Calendar');
  String get navFlashcards => _t('Flashcard', 'Flashcards');
  String get navNotes => _t('Notes', 'Notes');
  String get navProfile => _t('Profil', 'Profile');

  // ---------- Masuk ----------
  String get tagline => _t(
    'Catat tugas, jadwal kuliah, flashcard, dan catatan di satu tempat.',
    'Track tasks, class schedules, flashcards, and notes in one place.',
  );
  String get start => _t('Mulai', 'Start');
  String get processing => _t('Memproses…', 'Processing…');
  String get signInFailed => _t('Gagal masuk. Coba lagi.', 'Failed to sign in. Try again.');
  String get noAccountNote =>
      _t('Tanpa akun. Semua data tersimpan di perangkat ini.', 'No account needed. All data stays on this device.');
  String get stickerQuiz => _t('Kuis Bab 3 · 13:00', 'Chapter 3 quiz · 13:00');
  String get stickerClass => _t('Kalkulus 08:00', 'Calculus 08:00');
  String get stickerCards => _t('5 kartu', '5 cards');

  // ---------- Top bar ----------
  String get hello => _t('Halo,', 'Hello,');
  String get helloAlone => _t('Halo 👋', 'Hello 👋');

  // ---------- Tugas ----------
  String get addTask => _t('Tambah tugas', 'Add task');
  String get noTasks => _t('Belum ada tugas. Tekan + untuk menambah.', 'No tasks yet. Tap + to add one.');
  String get noTasksMatch => _t('Tidak ada tugas yang cocok dengan filter.', 'No tasks match this filter.');
  String get overdue => _t('Terlambat', 'Overdue');
  String get today => _t('Hari ini', 'Today');
  String get upcoming => _t('Akan datang', 'Upcoming');
  String get noDeadline => _t('Tanpa deadline', 'No deadline');
  String get done => _t('Selesai', 'Done');
  String get notDone => _t('Belum selesai', 'Not done');
  String taskCount(int n) => _t('$n tugas', n == 1 ? '1 task' : '$n tasks');
  String get taskDeleted => _t('Tugas dihapus', 'Task deleted');
  String get undo => _t('Urungkan', 'Undo');
  String get restoreFailed => _t('Gagal mengembalikan tugas.', 'Failed to restore the task.');
  String get markDone => _t('Tandai selesai', 'Mark as done');
  String get markNotDone => _t('Tandai belum selesai', 'Mark as not done');
  String get noTasksToday => _t('Tidak ada tugas hari ini', 'No tasks today');
  String tasksToday(int n) => _t('$n tugas hari ini', n == 1 ? '1 task today' : '$n tasks today');
  String overdueCount(int n) => _t('$n terlambat', '$n overdue');
  String upcomingCount(int n) => _t('$n akan datang', '$n upcoming');
  String get todayUpper => _t('HARI INI', 'TODAY');
  String get newTask => _t('Tugas Baru', 'New Task');
  String get titleField => _t('Judul *', 'Title *');
  String get description => _t('Deskripsi', 'Description');
  String get deadline => _t('Deadline', 'Deadline');
  String get pickDeadline => _t('Pilih deadline', 'Pick a deadline');
  String get clearDeadline => _t('Hapus deadline', 'Clear deadline');
  String get task => _t('Tugas', 'Task');
  String get editTask => _t('Ubah Tugas', 'Edit Task');
  String get deleteTaskTitle => _t('Hapus tugas?', 'Delete task?');
  String deleteTaskBody(String title) =>
      _t('"$title" akan dihapus permanen.', '"$title" will be deleted permanently.');
  String get taskNotFound => _t('Tugas tidak ditemukan. Mungkin sudah dihapus.', 'Task not found. It may have been deleted.');

  // ---------- Kalender ----------
  String get calendar => _t('Kalender', 'Calendar');
  String get courseList => _t('Daftar mata kuliah', 'Course list');
  String get addCourse => _t('Tambah mata kuliah', 'Add course');
  String agendaCount(int n) => _t('$n agenda', n == 1 ? '1 item' : '$n items');
  String get noAgenda => _t('Tidak ada jadwal atau tugas.', 'No classes or tasks.');
  String get month => _t('Bulan', 'Month');
  String get week => _t('Minggu', 'Week');
  String get prevMonth => _t('Bulan sebelumnya', 'Previous month');
  String get nextMonth => _t('Bulan berikutnya', 'Next month');
  String get prevWeek => _t('Minggu sebelumnya', 'Previous week');
  String get nextWeek => _t('Minggu berikutnya', 'Next week');

  // ---------- Mata kuliah ----------
  String get deleteCourseTitle => _t('Hapus mata kuliah?', 'Delete course?');
  String get deleteCourseBody => _t(
    'Tugas, flashcard, dan catatan terkait tidak ikut terhapus.',
    'Related tasks, flashcards, and notes will not be deleted.',
  );
  String get noCourses => _t('Belum ada mata kuliah.', 'No courses yet.');
  String absences(int n, int? max) =>
      max != null ? _t('Tidak masuk · $n/$max', 'Absent · $n/$max') : _t('Tidak masuk · ${n}x', 'Absent · ${n}x');
  String get decAbsence => _t('Kurangi tidak masuk', 'Decrease absences');
  String get incAbsence => _t('Tambah tidak masuk', 'Increase absences');
  String get editCourse => _t('Ubah Mata Kuliah', 'Edit Course');
  String get newCourse => _t('Mata Kuliah Baru', 'New Course');
  String get deleteCourse => _t('Hapus mata kuliah', 'Delete course');
  String get nameField => _t('Nama *', 'Name *');
  String get lecturer => _t('Dosen', 'Lecturer');
  String get room => _t('Ruangan', 'Room');
  String get dayField => _t('Hari *', 'Day *');
  String get startTime => _t('Jam mulai *', 'Start time *');
  String get endTime => _t('Jam selesai *', 'End time *');
  String get endAfterStart => _t('Jam selesai harus setelah jam mulai', 'End time must be after start time');
  String get absent => _t('Tidak masuk', 'Absent');
  String timesCount(int n) => _t('$n kali', '${n}x');
  String get absenceLimit => _t('Batas tidak masuk', 'Absence limit');
  String get absenceLimitHint => _t('Mis. 3', 'E.g. 3');
  String get number1to50 => _t('Angka 1–50', 'Number 1–50');

  // ---------- Flashcard ----------
  String get flashcards => _t('Flashcard', 'Flashcards');
  String get addCard => _t('Tambah kartu', 'Add card');
  String deleteCardsTitle(int n) => _t('Hapus $n kartu?', n == 1 ? 'Delete 1 card?' : 'Delete $n cards?');
  String get deleteCardsBody => _t('Kartu yang dipilih akan dihapus permanen.', 'Selected cards will be deleted permanently.');
  String get cancelSelect => _t('Batal pilih', 'Cancel selection');
  String selectedCount(int n) => _t('$n dipilih', '$n selected');
  String get unselectAll => _t('Batal semua', 'Deselect all');
  String get selectAll => _t('Pilih semua', 'Select all');
  String get noCards => _t('Belum ada kartu.', 'No cards yet.');
  String get allCards => _t('Semua kartu', 'All cards');
  String cardCount(int n) => _t('$n kartu', n == 1 ? '1 card' : '$n cards');
  String get select => _t('Pilih', 'Select');
  String get selectHint => _t(
    'Ketuk kartu untuk mengubah. Tahan atau ketuk Pilih untuk menghapus banyak.',
    'Tap a card to edit it. Long-press or tap Select to delete several.',
  );
  String get study => _t('Belajar', 'Study');
  String studyCourse(String name) => _t('Belajar · $name', 'Study · $name');
  String get studyMode => _t('MODE BELAJAR', 'STUDY MODE');
  String studyCards(int n) => _t('Belajar $n kartu', n == 1 ? 'Study 1 card' : 'Study $n cards');
  String tapToStart(String scope) => _t('$scope · ketuk untuk mulai', '$scope · tap to start');
  String get prevCard => _t('Kartu sebelumnya', 'Previous card');
  String get nextCard => _t('Kartu berikutnya', 'Next card');
  String get swipeHint => _t('‹  Geser untuk kartu lain  ›', '‹  Swipe for other cards  ›');
  String get front => _t('DEPAN', 'FRONT');
  String get backSide => _t('BELAKANG', 'BACK');
  String get tapToFlip => _t('Ketuk untuk membalik', 'Tap to flip');
  String get flip => _t('Balik', 'Flip');
  String get newCard => _t('Kartu Baru', 'New Card');
  String get frontField => _t('Depan *', 'Front *');
  String get backField => _t('Belakang *', 'Back *');
  String get editCard => _t('Ubah Kartu', 'Edit Card');
  String get cardNotFound => _t('Kartu tidak ditemukan. Mungkin sudah dihapus.', 'Card not found. It may have been deleted.');

  // Pengulangan berjarak
  String get gradeAgain => _t('Lupa', 'Again');
  String get gradeHard => _t('Ragu', 'Hard');
  String get gradeGood => _t('Ingat', 'Good');
  String get gradePrompt => _t('Balik kartu, lalu nilai seberapa ingat kamu.', 'Flip the card, then rate how well you knew it.');
  String get relearnSoon => _t('<10 mnt', '<10 min');
  String intervalDays(int n) => _t('$n hari', n == 1 ? '1 day' : '$n days');
  String dueCards(int n) => _t('$n kartu jatuh tempo', n == 1 ? '1 card due' : '$n cards due');
  String get allCaughtUp => _t('Semua kartu sudah diulang', 'All caught up');
  String get allCaughtUpBody => _t(
    'Tidak ada kartu yang jatuh tempo sekarang. Kartu muncul lagi sesuai jadwal ulangnya.',
    'No cards are due right now. Cards come back on their review schedule.',
  );
  String nextDue(String when) => _t('Kartu berikutnya: $when', 'Next card: $when');
  String get practiceAll => _t('Latihan semua kartu', 'Practice all cards');
  String get practiceHint =>
      _t('Mode latihan: jadwal ulang tidak berubah.', 'Practice mode: review schedule is not changed.');
  String get sessionDone => _t('Sesi selesai', 'Session complete');
  String sessionDoneBody(int n) =>
      _t('Kerja bagus! $n kartu sudah dinilai.', n == 1 ? 'Nice work! 1 card reviewed.' : 'Nice work! $n cards reviewed.');
  String get finish => _t('Selesai', 'Done');

  // ---------- Catatan ----------
  String get notes => _t('Notes', 'Notes');
  String get addNote => _t('Tambah catatan', 'Add note');
  String get noNotes => _t('Belum ada catatan.', 'No notes yet.');
  String get noNotesMatch => _t('Tidak ada catatan untuk mata kuliah ini.', 'No notes for this course.');
  String get note => _t('Catatan', 'Note');
  String get newNote => _t('Catatan Baru', 'New Note');
  String get deleteNoteTitle => _t('Hapus catatan?', 'Delete note?');
  String deleteNoteBody(String title) =>
      _t('Catatan "$title" akan dihapus permanen.', 'The note "$title" will be deleted permanently.');
  String get noteTitleHint => _t('Judul catatan', 'Note title');
  String get startWriting => _t('Mulai menulis…', 'Start writing…');
  String get justNow => _t('Baru saja', 'Just now');
  String editedMinutes(int n) => _t('Diubah $n menit lalu', n == 1 ? 'Edited 1 minute ago' : 'Edited $n minutes ago');
  String editedHours(int n) => _t('Diubah $n jam lalu', n == 1 ? 'Edited 1 hour ago' : 'Edited $n hours ago');
  String get yesterday => _t('Kemarin', 'Yesterday');
  String get tomorrow => _t('Besok', 'Tomorrow');

  // ---------- Lampiran catatan ----------
  String get attachments => _t('Lampiran', 'Attachments');
  String get attachmentsHint => _t('Foto, PDF, Word, PPT, Excel, dan file lain.', 'Photos, PDF, Word, PPT, Excel and other files.');
  String get addAttachment => _t('Tambah', 'Add');
  String get attachPhotoGallery => _t('Foto dari galeri', 'Photo from gallery');
  String get attachTakePhoto => _t('Ambil foto', 'Take a photo');
  String get attachFile => _t('File (PDF, Word, PPT, Excel, dll.)', 'File (PDF, Word, PPT, Excel, etc.)');
  String get removeAttachment => _t('Hapus lampiran', 'Remove attachment');
  String get attachmentMissing => _t('File tidak ditemukan di perangkat ini', 'File not found on this device');
  String get cannotOpenFile => _t('Tidak ada aplikasi untuk membuka file ini.', 'No app can open this file.');
  String get attachmentAddFailed => _t('Gagal menambahkan lampiran.', 'Could not add the attachment.');
  String attachmentTooLarge(String name, int maxMb) =>
      _t('"$name" lebih besar dari $maxMb MB.', '"$name" is larger than $maxMb MB.');
  String attachmentLimit(int max) =>
      _t('Maksimal $max lampiran per catatan.', 'Up to $max attachments per note.');

  // ---------- Bentrok jadwal ----------
  String get scheduleConflictTitle => _t('Jadwal bentrok', 'Schedule conflict');
  String scheduleConflictBody(String day, String list) => _t(
    'Pada hari $day, jam ini beririsan dengan:\n$list\n\nTetap simpan jadwal ini?',
    'On $day, these times overlap with:\n$list\n\nSave this schedule anyway?',
  );
  String get saveAnyway => _t('Tetap simpan', 'Save anyway');
  String get changeSchedule => _t('Ubah jadwal', 'Change schedule');

  // ---------- Widget layar utama ----------
  String get widgetSignedOut => _t('Buka Catatin untuk masuk', 'Open Catatin to sign in');
  String get widgetEmpty => _t('Tidak ada agenda 2 minggu ke depan', 'Nothing scheduled for the next 2 weeks');
  String get widgetDue => _t('Tenggat', 'Due');

  // ---------- Profil & pengaturan ----------
  String get profile => _t('Profil', 'Profile');
  String get changePhoto => _t('Ganti foto', 'Change photo');
  String get rename => _t('Ubah nama', 'Change name');
  String get name => _t('Nama', 'Name');
  String get signOut => _t('Keluar', 'Sign out');
  String get signOutTitle => _t('Keluar dari Catatin?', 'Sign out of Catatin?');
  String get signOutBody => _t(
    'Datamu tetap tersimpan di perangkat ini. Tekan Mulai untuk masuk lagi.',
    'Your data stays on this device. Tap Start to sign in again.',
  );
  String get signOutFailed => _t('Gagal keluar. Coba lagi.', 'Failed to sign out. Try again.');
  String get defaultUserName => _t('Pengguna Catatin', 'Catatin User');
  String get sectionLearning => _t('Belajar', 'Learning');
  String get sectionPreferences => _t('Preferensi', 'Preferences');
  String get sectionData => _t('Data & cadangan', 'Data & backup');
  String get language => _t('Bahasa', 'Language');
  String get chooseLanguage => _t('Pilih bahasa', 'Choose language');

  // ---------- Tampilan ----------
  String get appearance => _t('Tampilan', 'Appearance');
  String get themeModeLabel => _t('Mode', 'Mode');
  String get themeSystem => _t('Sistem', 'System');
  String get themeLight => _t('Terang', 'Light');
  String get themeDark => _t('Gelap', 'Dark');
  String get accentColor => _t('Warna aksen', 'Accent color');
  String accentName(String key) => switch (key) {
    'violet' => _t('Ungu', 'Violet'),
    'blue' => _t('Biru', 'Blue'),
    'teal' => _t('Teal', 'Teal'),
    'green' => _t('Hijau', 'Green'),
    'orange' => _t('Oranye', 'Orange'),
    'pink' => _t('Merah muda', 'Pink'),
    'red' => _t('Merah', 'Red'),
    _ => _t('Abu', 'Slate'),
  };

  // ---------- Notifikasi ----------
  String get notifications => _t('Notifikasi', 'Notifications');
  String get notificationsOn => _t('Aktif', 'On');
  String get notificationsOff => _t('Nonaktif', 'Off');
  String get notificationsAll => _t('Izinkan notifikasi', 'Allow notifications');
  String get notificationsAllHint =>
      _t('Pengingat dijadwalkan di perangkat, tanpa internet.', 'Reminders are scheduled on the device, offline.');
  String get taskReminders => _t('Pengingat deadline tugas', 'Task deadline reminders');
  String get taskRemindersHint =>
      _t('Kirim pengingat sebelum deadline tugas yang belum selesai.', 'Remind me before unfinished tasks are due.');
  String get classReminders => _t('Pengingat jadwal kuliah', 'Class schedule reminders');
  String get classRemindersHint =>
      _t('Kirim pengingat setiap minggu sebelum kelas dimulai.', 'Remind me every week before a class starts.');
  String get remindBefore => _t('Ingatkan sebelum', 'Remind me before');
  String leadTime(int minutes) {
    if (minutes == 0) return _t('Tepat waktu', 'On time');
    if (minutes % 1440 == 0) {
      final d = minutes ~/ 1440;
      return _t('$d hari', d == 1 ? '1 day' : '$d days');
    }
    if (minutes % 60 == 0) {
      final h = minutes ~/ 60;
      return _t('$h jam', h == 1 ? '1 hour' : '$h hours');
    }
    return _t('$minutes menit', '$minutes minutes');
  }

  String get testNotification => _t('Kirim notifikasi uji', 'Send a test notification');
  String get testNotificationTitle => _t('Notifikasi Catatin aktif', 'Catatin notifications are on');
  String get testNotificationBody =>
      _t('Pengingat tugas dan kelas akan muncul seperti ini.', 'Task and class reminders will look like this.');
  String get testNotificationSent => _t('Notifikasi uji dikirim.', 'Test notification sent.');
  String get permissionDenied => _t(
    'Izin notifikasi ditolak. Aktifkan lewat Pengaturan Android.',
    'Notification permission denied. Enable it in Android Settings.',
  );
  String scheduledCount(int n) => _t('$n pengingat terjadwal', n == 1 ? '1 reminder scheduled' : '$n reminders scheduled');
  String get channelTasks => _t('Deadline tugas', 'Task deadlines');
  String get channelTasksDesc => _t('Pengingat sebelum deadline tugas', 'Reminders before task deadlines');
  String get channelClasses => _t('Jadwal kuliah', 'Class schedule');
  String get channelClassesDesc => _t('Pengingat sebelum kelas dimulai', 'Reminders before classes start');
  String taskReminderTitle(String title) => _t('Deadline: $title', 'Due: $title');
  String taskReminderBody(int minutes, String due, String? course) {
    final when = minutes == 0 ? _t('Deadline sekarang', 'Due now') : _t('${leadTime(minutes)} lagi', 'in ${leadTime(minutes)}');
    return [when, due, ?course].join(' · ');
  }

  String classReminderTitle(String name) => _t('Kelas: $name', 'Class: $name');
  String classReminderBody(int minutes, String time, String? room) {
    final when = minutes == 0 ? _t('Dimulai sekarang', 'Starting now') : _t('Mulai ${leadTime(minutes)} lagi', 'Starts in ${leadTime(minutes)}');
    return [when, time, ?room].join(' · ');
  }

  // ---------- Ringkasan belajar ----------
  String get progress => _t('Ringkasan Belajar', 'Learning Summary');
  String get progressMenu => _t('Ringkasan belajar', 'Learning summary');
  String get progressMenuHint =>
      _t('Streak, kartu dipelajari, dan progres tugas', 'Streak, cards studied, and task progress');
  String get streakLabel => _t('STREAK BELAJAR', 'STUDY STREAK');
  String streakDays(int n) => _t('$n hari berturut-turut', n == 1 ? '1 day in a row' : '$n days in a row');
  String get streakZero => _t('Belum ada streak', 'No streak yet');
  String get streakHintZero =>
      _t('Belajar flashcard atau selesaikan tugas hari ini untuk memulai.', 'Study flashcards or finish a task today to start one.');
  String get streakHintKeep => _t('Pertahankan dengan belajar lagi hari ini.', 'Keep it going by studying again today.');
  String get streakHintDone => _t('Hari ini sudah tercatat. Mantap!', 'Today is already counted. Nice!');
  String get thisWeek => _t('7 hari terakhir', 'Last 7 days');
  String get cardsStudied => _t('Kartu dipelajari', 'Cards studied');
  String get studyMinutes => _t('Menit belajar', 'Study minutes');
  String get studySessions => _t('Sesi belajar', 'Study sessions');
  String get tasksCompleted => _t('Tugas selesai', 'Tasks completed');
  String get cardsPerDay => _t('Kartu dipelajari per hari', 'Cards studied per day');
  String get taskProgress => _t('Progres tugas', 'Task progress');
  String tasksDoneOf(int done, int total) => _t('$done dari $total tugas selesai', '$done of $total tasks done');
  String get perCourse => _t('Per mata kuliah', 'By course');
  String get noCourseLabel => _t('Tanpa mata kuliah', 'No course');
  String courseStats(int cards, int studied, int notes) => _t(
    '$cards kartu · $studied kali dipelajari · $notes catatan',
    '$cards cards · studied $studied times · $notes notes',
  );
  String get attendanceSafe => _t('Absensi aman', 'Attendance OK');
  String get attendanceLimit => _t('Batas absensi tercapai', 'Absence limit reached');
  String get progressEmpty => _t(
    'Belum ada aktivitas. Mulai belajar flashcard atau selesaikan tugas.',
    'No activity yet. Start studying flashcards or finish some tasks.',
  );
  String get overviewTotals => _t('Total data', 'Totals');
  String get totalTasks => _t('Tugas', 'Tasks');
  String get totalCards => _t('Kartu', 'Cards');
  String get totalNotes => _t('Catatan', 'Notes');
  String get totalCourses => _t('Matkul', 'Courses');

  // ---------- Pencarian ----------
  String get searchHint =>
      _t('Cari tugas, matkul, kartu, catatan…', 'Search tasks, courses, cards, notes…');
  String get searchEmptyPrompt => _t('Ketik untuk mencari di semua data.', 'Type to search across all your data.');
  String get searchNoResults => _t('Tidak ada hasil.', 'No results.');
  String resultCount(int n) => _t('$n hasil', n == 1 ? '1 result' : '$n results');
  String get clearSearch => _t('Hapus pencarian', 'Clear search');
  String get filterCourse => _t('Filter mata kuliah', 'Filter by course');
  String get typeTasks => _t('Tugas', 'Tasks');
  String get typeCourses => _t('Matkul', 'Courses');
  String get typeCards => _t('Kartu', 'Cards');
  String get typeNotes => _t('Catatan', 'Notes');
  String get answer => _t('Jawaban', 'Answer');
  String get close => _t('Tutup', 'Close');

  // ---------- Cadangan ----------
  String get exportData => _t('Ekspor data (JSON)', 'Export data (JSON)');
  String get exportDataHint =>
      _t('Simpan cadangan untuk dipindah ke HP lain', 'Save a backup to move to another phone');
  String get importData => _t('Impor data (JSON)', 'Import data (JSON)');
  String get importDataHint => _t('Pulihkan dari file cadangan Catatin', 'Restore from a Catatin backup file');
  String get exportSuccess => _t('Cadangan berhasil disimpan.', 'Backup saved.');
  String get exportFailed => _t('Gagal mengekspor data.', 'Failed to export data.');
  String get importConfirmTitle => _t('Ganti data dengan cadangan?', 'Replace data with the backup?');
  String importConfirmBody(String summary) => _t(
    'Semua data di perangkat ini akan diganti dengan isi cadangan:\n$summary',
    'All data on this device will be replaced with the backup contents:\n$summary',
  );
  String get importConfirm => _t('Ganti data', 'Replace data');
  String get importSuccess => _t('Data berhasil dipulihkan.', 'Data restored.');
  String get importFailed => _t('Gagal mengimpor data.', 'Failed to import data.');
  String get importInvalid =>
      _t('File bukan cadangan Catatin yang valid.', 'This file is not a valid Catatin backup.');
  String get importTooNew => _t(
    'Cadangan dibuat oleh versi Catatin yang lebih baru. Perbarui aplikasi dulu.',
    'This backup was made by a newer Catatin version. Update the app first.',
  );
  String backupSummary(int tasks, int courses, int cards, int notes) => _t(
    '$tasks tugas, $courses mata kuliah, $cards kartu, $notes catatan',
    '$tasks tasks, $courses courses, $cards cards, $notes notes',
  );
}

/// Memuat [S] sesuai locale `MaterialApp` dan menyelaraskan [S.current].
class SDelegate extends LocalizationsDelegate<S> {
  const SDelegate();

  @override
  bool isSupported(Locale locale) => AppLanguage.values.any((l) => l.code == locale.languageCode);

  @override
  Future<S> load(Locale locale) => SynchronousFuture(S.current = S.of(AppLanguage.fromCode(locale.languageCode)));

  @override
  bool shouldReload(SDelegate old) => false;
}

extension StringsContext on BuildContext {
  /// Teks dalam bahasa aktif. Tanpa [SDelegate] (mis. widget test) jatuh ke [S.current].
  S get s => Localizations.of<S>(this, S) ?? S.current;
}
