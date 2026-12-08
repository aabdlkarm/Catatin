import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Bahasa yang didukung aplikasi.
enum AppLanguage {
  id('id', 'ID', 'Bahasa Indonesia'),
  en('en', 'US', 'English'),
  zh('zh', 'CN', '简体中文');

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

/// Semua teks antarmuka dalam tiga bahasa (Indonesia, Inggris, Mandarin).
///
/// Widget memakai `context.s` (ikut berganti saat bahasa diubah); kode non-UI
/// (validasi, format tanggal, notifikasi) memakai [S.current].
class S {
  const S._(this.lang);

  static const id = S._(AppLanguage.id);
  static const en = S._(AppLanguage.en);
  static const zh = S._(AppLanguage.zh);

  static S of(AppLanguage l) => switch (l) {
    AppLanguage.id => id,
    AppLanguage.en => en,
    AppLanguage.zh => zh,
  };

  /// Bahasa aktif untuk kode di luar widget. Diperbarui oleh [SDelegate].
  static S current = id;

  final AppLanguage lang;

  String _t(String id, String en, String zh) => switch (lang) {
    AppLanguage.id => id,
    AppLanguage.en => en,
    AppLanguage.zh => zh,
  };

  String get dateLocale => lang.dateLocale;

  // ---------- Umum ----------
  String get save => _t('Simpan', 'Save', '保存');
  String get cancel => _t('Batal', 'Cancel', '取消');
  String get delete => _t('Hapus', 'Delete', '删除');
  String get edit => _t('Ubah', 'Edit', '编辑');
  String get back => _t('Kembali', 'Back', '返回');
  String get retry => _t('Coba lagi', 'Try again', '重试');
  String get saveFailed => _t('Gagal menyimpan. Coba lagi.', 'Failed to save. Try again.', '保存失败，请重试。');
  String get deleteFailed => _t('Gagal menghapus. Coba lagi.', 'Failed to delete. Try again.', '删除失败，请重试。');
  String get loadFailed => _t('Gagal memuat data.', 'Failed to load data.', '加载数据失败。');
  String get loadFailedHint => _t(
    'Periksa koneksi internetmu, lalu coba lagi.',
    'Check your internet connection, then try again.',
    '请检查网络连接后重试。',
  );
  String get required => _t('Wajib diisi', 'Required', '必填');
  String maxChars(int max) => _t('Maksimal $max karakter', 'Maximum $max characters', '最多 $max 个字符');
  String get optional => _t('Opsional', 'Optional', '选填');
  String get all => _t('Semua', 'All', '全部');
  String get course => _t('Mata kuliah', 'Course', '课程');
  String get courses => _t('Mata Kuliah', 'Courses', '课程');
  String get chooseCourse => _t('Pilih mata kuliah', 'Choose a course', '选择课程');
  String get manageCourses => _t('Atur & absensi', 'Manage & attendance', '管理与考勤');
  String get addNewCourse => _t('Tambah mata kuliah baru', 'Add a new course', '添加新课程');
  String get allCourses => _t('Semua mata kuliah', 'All courses', '全部课程');
  String get search => _t('Cari', 'Search', '搜索');
  String get color => _t('Warna', 'Color', '颜色');

  List<String> get dayNames => switch (lang) {
    AppLanguage.id => const ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'],
    AppLanguage.en => const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
    AppLanguage.zh => const ['星期一', '星期二', '星期三', '星期四', '星期五', '星期六', '星期日'],
  };

  List<String> get dayShort => switch (lang) {
    AppLanguage.id => const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
    AppLanguage.en => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    AppLanguage.zh => const ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
  };

  // ---------- Navigasi ----------
  String get navTasks => _t('Tugas', 'Tasks', '任务');
  String get navCalendar => _t('Kalender', 'Calendar', '日历');
  String get navFlashcards => _t('Flashcard', 'Flashcards', '闪卡');
  String get navNotes => _t('Notes', 'Notes', '笔记');
  String get navProfile => _t('Profil', 'Profile', '我的');

  // ---------- Masuk ----------
  String get tagline => _t(
    'Catat tugas, jadwal kuliah, flashcard, dan catatan di satu tempat.',
    'Track tasks, class schedules, flashcards, and notes in one place.',
    '在一个地方记录任务、课程表、闪卡和笔记。',
  );
  String get start => _t('Mulai', 'Start', '开始使用');
  String get processing => _t('Memproses…', 'Processing…', '处理中…');
  String get signInFailed => _t('Gagal masuk. Coba lagi.', 'Failed to sign in. Try again.', '进入失败，请重试。');
  String get noAccountNote => _t(
    'Tanpa akun. Semua data tersimpan di perangkat ini.',
    'No account needed. All data stays on this device.',
    '无需账号，所有数据仅保存在此设备上。',
  );
  String get stickerQuiz => _t('Kuis Bab 3 · 13:00', 'Chapter 3 quiz · 13:00', '第3章测验 · 13:00');
  String get stickerClass => _t('Kalkulus 08:00', 'Calculus 08:00', '微积分 08:00');
  String get stickerCards => _t('5 kartu', '5 cards', '5 张卡片');

  // ---------- Top bar ----------
  String get hello => _t('Halo,', 'Hello,', '你好呀，');
  String get helloAlone => _t('Halo 👋', 'Hello 👋', '你好呀 👋');

  // ---------- Tugas, Ujian/Kuis & Sub-tugas ----------
  String get addTask => _t('Tambah tugas', 'Add task', '添加任务');
  String get noTasks => _t('Belum ada tugas. Tekan + untuk menambah.', 'No tasks yet. Tap + to add one.', '暂无任务，点击 + 添加。');
  String get noTasksMatch => _t('Tidak ada tugas yang cocok dengan filter.', 'No tasks match this filter.', '没有符合筛选条件的任务。');
  String get overdue => _t('Terlambat', 'Overdue', '已逾期');
  String get today => _t('Hari ini', 'Today', '今天');
  String get upcoming => _t('Akan datang', 'Upcoming', '即将到期');
  String get noDeadline => _t('Tanpa deadline', 'No deadline', '无截止日期');
  String get done => _t('Selesai', 'Done', '已完成');
  String get notDone => _t('Belum selesai', 'Not done', '未完成');
  String taskCount(int n) => _t('$n tugas', n == 1 ? '1 task' : '$n tasks', '$n 项任务');
  String get taskDeleted => _t('Tugas dihapus', 'Task deleted', '任务已删除');
  String get undo => _t('Urungkan', 'Undo', '撤销');
  String get restoreFailed => _t('Gagal mengembalikan tugas.', 'Failed to restore the task.', '恢复任务失败。');
  String get markDone => _t('Tandai selesai', 'Mark as done', '标记为已完成');
  String get markNotDone => _t('Tandai belum selesai', 'Mark as not done', '标记为未完成');
  String get noTasksToday => _t('Tidak ada tugas hari ini', 'No tasks today', '今天没有任务');
  String tasksToday(int n) => _t('$n tugas hari ini', n == 1 ? '1 task today' : '$n tasks today', '今天有 $n 项任务');
  String overdueCount(int n) => _t('$n terlambat', '$n overdue', '$n 项已逾期');
  String upcomingCount(int n) => _t('$n akan datang', '$n upcoming', '$n 项即将到期');
  String get todayUpper => _t('HARI INI', 'TODAY', '今天');
  String get todayOverview => _t('Ringkasan Hari Ini', 'Today Overview', '今日概览');
  String get noClassesToday => _t('Tidak ada jadwal kuliah hari ini', 'No classes scheduled today', '今天没有课程安排');
  String get classOngoing => _t('Berlangsung', 'Ongoing', '进行中');
  String get nextClassLabel => _t('Berikutnya', 'Next', '下一节');
  String urgentTasksPill(int n) => _t('$n tugas aktif', n == 1 ? '1 due task' : '$n due tasks', '$n 项待办任务');
  String dueFlashcardsPill(int n) => _t('$n kartu jatuh tempo', n == 1 ? '1 card due' : '$n cards due', '$n 张闪卡待复习');
  String get examTag => _t('Ujian / Kuis', 'Exam / Quiz', '考试 / 测验');
  String get examTagHint => _t(
    'Tampilkan hitung mundur & hubungkan ke Review H-1',
    'Show countdown & link to Exam-Eve Review',
    '显示倒计时并关联考前重点复习',
  );
  String examCountdown(int days) {
    if (days < 0) return _t('Ujian lewat', 'Exam passed', '考试已过');
    if (days == 0) return _t('Ujian Hari Ini', 'Exam Today', '今日考试');
    return _t('H-$days Ujian', '${days}d to Exam', '距考试 $days 天');
  }

  String get subtasks => _t('Sub-tugas / Checklist', 'Sub-tasks / Checklist', '子任务 / 清单');
  String get addSubtaskHint => _t('Tambah langkah tugas…', 'Add a step…', '添加步骤…');
  String get addSubtask => _t('Tambah langkah', 'Add step', '添加步骤');
  String subtaskProgress(int done, int total) => _t('$done/$total selesai', '$done/$total done', '已完成 $done/$total');
  String get newTask => _t('Tugas Baru', 'New Task', '新建任务');
  String get titleField => _t('Judul *', 'Title *', '标题 *');
  String get description => _t('Deskripsi', 'Description', '描述');
  String get deadline => _t('Deadline', 'Deadline', '截止时间');
  String get pickDeadline => _t('Pilih deadline', 'Pick a deadline', '选择截止时间');
  String get clearDeadline => _t('Hapus deadline', 'Clear deadline', '清除截止时间');
  String get task => _t('Tugas', 'Task', '任务');
  String get editTask => _t('Ubah Tugas', 'Edit Task', '编辑任务');
  String get deleteTaskTitle => _t('Hapus tugas?', 'Delete task?', '删除任务？');
  String deleteTaskBody(String title) => _t(
    '"$title" akan dihapus permanen.',
    '"$title" will be deleted permanently.',
    '“$title”将被永久删除。',
  );
  String get taskNotFound => _t(
    'Tugas tidak ditemukan. Mungkin sudah dihapus.',
    'Task not found. It may have been deleted.',
    '未找到该任务，可能已被删除。',
  );

  // ---------- Kalender ----------
  String get calendar => _t('Kalender', 'Calendar', '日历');
  String get courseList => _t('Daftar mata kuliah', 'Course list', '课程列表');
  String get addCourse => _t('Tambah mata kuliah', 'Add course', '添加课程');
  String agendaCount(int n) => _t('$n agenda', n == 1 ? '1 item' : '$n items', '$n 项日程');
  String get noAgenda => _t('Tidak ada jadwal atau tugas.', 'No classes or tasks.', '暂无课程或任务。');
  String get month => _t('Bulan', 'Month', '月');
  String get week => _t('Minggu', 'Week', '周');
  String get prevMonth => _t('Bulan sebelumnya', 'Previous month', '上个月');
  String get nextMonth => _t('Bulan berikutnya', 'Next month', '下个月');
  String get prevWeek => _t('Minggu sebelumnya', 'Previous week', '上一周');
  String get nextWeek => _t('Minggu berikutnya', 'Next week', '下一周');

  // ---------- Mata kuliah & Course Hub ----------
  String get deleteCourseTitle => _t('Hapus mata kuliah?', 'Delete course?', '删除课程？');
  String get deleteCourseBody => _t(
    'Tugas, flashcard, dan catatan terkait tidak ikut terhapus.',
    'Related tasks, flashcards, and notes will not be deleted.',
    '关联的任务、闪卡和笔记不会被删除。',
  );
  String get noCourses => _t('Belum ada mata kuliah.', 'No courses yet.', '暂无课程。');
  String get courseNotFound => _t(
    'Mata kuliah tidak ditemukan. Mungkin sudah dihapus.',
    'Course not found. It may have been deleted.',
    '未找到该课程，可能已被删除。',
  );
  String get noTasksForCourse => _t(
    'Belum ada tugas untuk mata kuliah ini.',
    'No tasks for this course yet.',
    '该课程下暂无任务。',
  );
  String get noCardsForCourse => _t(
    'Belum ada flashcard untuk mata kuliah ini.',
    'No flashcards for this course yet.',
    '该课程下暂无闪卡。',
  );
  String absences(int n, int? max) => max != null
      ? _t('Tidak masuk · $n/$max', 'Absent · $n/$max', '缺勤 · $n/$max')
      : _t('Tidak masuk · ${n}x', 'Absent · ${n}x', '缺勤 · $n次');
  String get attendanceWarning => _t('Sisa 1x absen', '1 absence left', '仅剩 1 次缺勤机会');
  String get decAbsence => _t('Kurangi tidak masuk', 'Decrease absences', '减少缺勤次数');
  String get incAbsence => _t('Tambah tidak masuk', 'Increase absences', '增加缺勤次数');
  String get editCourse => _t('Ubah Mata Kuliah', 'Edit Course', '编辑课程');
  String get newCourse => _t('Mata Kuliah Baru', 'New Course', '新建课程');
  String get deleteCourse => _t('Hapus mata kuliah', 'Delete course', '删除课程');
  String get nameField => _t('Nama *', 'Name *', '课程名称 *');
  String get lecturer => _t('Dosen', 'Lecturer', '任课教师');
  String get room => _t('Ruangan', 'Room', '教室');
  String get dayField => _t('Hari *', 'Day *', '星期 *');
  String get startTime => _t('Jam mulai *', 'Start time *', '开始时间 *');
  String get endTime => _t('Jam selesai *', 'End time *', '结束时间 *');
  String get endAfterStart => _t('Jam selesai harus setelah jam mulai', 'End time must be after start time', '结束时间必须晚于开始时间');
  String get absent => _t('Tidak masuk', 'Absent', '缺勤次数');
  String timesCount(int n) => _t('$n kali', '${n}x', '$n 次');
  String get absenceLimit => _t('Batas tidak masuk', 'Absence limit', '缺勤上限');
  String get absenceLimitHint => _t('Mis. 3', 'E.g. 3', '例如 3');
  String get number1to50 => _t('Angka 1–50', 'Number 1–50', '请输入 1–50 的数字');

  // ---------- Flashcard & Pomodoro ----------
  String get flashcards => _t('Flashcard', 'Flashcards', '闪卡');
  String get addCard => _t('Tambah kartu', 'Add card', '添加卡片');
  String deleteCardsTitle(int n) => _t(
    'Hapus $n kartu?',
    n == 1 ? 'Delete 1 card?' : 'Delete $n cards?',
    '删除 $n 张卡片？',
  );
  String get deleteCardsBody => _t(
    'Kartu yang dipilih akan dihapus permanen.',
    'Selected cards will be deleted permanently.',
    '所选卡片将被永久删除。',
  );
  String get cancelSelect => _t('Batal pilih', 'Cancel selection', '取消选择');
  String selectedCount(int n) => _t('$n dipilih', '$n selected', '已选 $n 项');
  String get unselectAll => _t('Batal semua', 'Deselect all', '取消全选');
  String get selectAll => _t('Pilih semua', 'Select all', '全选');
  String get noCards => _t('Belum ada kartu.', 'No cards yet.', '暂无卡片。');
  String get allCards => _t('Semua kartu', 'All cards', '全部卡片');
  String cardCount(int n) => _t('$n kartu', n == 1 ? '1 card' : '$n cards', '$n 张卡片');
  String get select => _t('Pilih', 'Select', '选择');
  String get selectHint => _t(
    'Ketuk kartu untuk mengubah. Tahan atau ketuk Pilih untuk menghapus banyak.',
    'Tap a card to edit it. Long-press or tap Select to delete several.',
    '点击卡片进行编辑，长按或点击“选择”可批量删除。',
  );
  String get study => _t('Belajar', 'Study', '学习');
  String studyCourse(String name) => _t('Belajar · $name', 'Study · $name', '学习 · $name');
  String get studyMode => _t('MODE BELAJAR', 'STUDY MODE', '学习模式');
  String studyCards(int n) => _t('Belajar $n kartu', n == 1 ? 'Study 1 card' : 'Study $n cards', '学习 $n 张卡片');
  String tapToStart(String scope) => _t('$scope · ketuk untuk mulai', '$scope · tap to start', '$scope · 点击开始');
  String get prevCard => _t('Kartu sebelumnya', 'Previous card', '上一张卡片');
  String get nextCard => _t('Kartu berikutnya', 'Next card', '下一张卡片');
  String get swipeHint => _t('‹  Geser untuk kartu lain  ›', '‹  Swipe for other cards  ›', '‹  滑动切换卡片  ›');
  String get front => _t('DEPAN', 'FRONT', '正面');
  String get backSide => _t('BELAKANG', 'BACK', '背面');
  String get tapToFlip => _t('Ketuk untuk membalik', 'Tap to flip', '点击翻转');
  String get flip => _t('Balik', 'Flip', '翻转');
  String get newCard => _t('Kartu Baru', 'New Card', '新建卡片');
  String get frontField => _t('Depan *', 'Front *', '正面 *');
  String get backField => _t('Belakang *', 'Back *', '背面 *');
  String get editCard => _t('Ubah Kartu', 'Edit Card', '编辑卡片');
  String get cardNotFound => _t(
    'Kartu tidak ditemukan. Mungkin sudah dihapus.',
    'Card not found. It may have been deleted.',
    '未找到该卡片，可能已被删除。',
  );
  String get examEveReview => _t('Review H-1 Ujian', 'Exam-Eve Review', '考前重点复习');
  String get examEveTitle => _t('Mode Review H-1 Ujian', 'Exam-Eve Review Mode', '考前突击复习模式');
  String examEveSubtitle(int n, String courses) => _t(
    '$n kartu perlu diulang · $courses',
    n == 1 ? '1 card to review · $courses' : '$n cards to review · $courses',
    '$n 张卡片待巩固 · $courses',
  );
  String get focusTimer => _t('Timer Fokus', 'Focus Timer', '专注计时器');
  String get focusPhase => _t('Fokus', 'Focus', '专注');
  String get breakPhase => _t('Istirahat', 'Break', '休息');
  String get customTimerTitle => _t('Atur Timer Fokus', 'Customize Focus Timer', '自定义专注计时');
  String focusMinutesLabel(int m) => _t('Durasi fokus: $m menit', 'Focus duration: $m min', '专注时长：$m 分钟');
  String breakMinutesLabel(int m) => _t('Durasi istirahat: $m menit', 'Break duration: $m min', '休息时长：$m 分钟');
  String get focusDoneMsg => _t(
    'Sesi fokus selesai! Waktunya istirahat.',
    'Focus session complete! Time for a break.',
    '专注时间结束！休息一下吧。',
  );
  String get breakDoneMsg => _t(
    'Waktu istirahat selesai! Siap fokus lagi.',
    'Break is over! Ready to focus again.',
    '休息结束！准备继续专注吧。',
  );
  String get resetTimer => _t('Atur ulang timer', 'Reset timer', '重置计时器');
  String get skipPhase => _t('Ganti sesi', 'Switch phase', '切换阶段');

  // Pengulangan berjarak
  String get gradeAgain => _t('Lupa', 'Again', '忘记');
  String get gradeHard => _t('Ragu', 'Hard', '模糊');
  String get gradeGood => _t('Ingat', 'Good', '记得');
  String get gradePrompt => _t(
    'Balik kartu, lalu nilai seberapa ingat kamu.',
    'Flip the card, then rate how well you knew it.',
    '翻转卡片后，根据记忆程度进行评分。',
  );
  String get relearnSoon => _t('<10 mnt', '<10 min', '<10 分钟');
  String intervalDays(int n) => _t('$n hari', n == 1 ? '1 day' : '$n days', '$n 天');
  String dueCards(int n) => _t('$n kartu jatuh tempo', n == 1 ? '1 card due' : '$n cards due', '$n 张卡片待复习');
  String get allCaughtUp => _t('Semua kartu sudah diulang', 'All caught up', '所有卡片已复习完');
  String get allCaughtUpBody => _t(
    'Tidak ada kartu yang jatuh tempo sekarang. Kartu muncul lagi sesuai jadwal ulangnya.',
    'No cards are due right now. Cards come back on their review schedule.',
    '目前没有到期的卡片，卡片将按复习计划再次出现。',
  );
  String nextDue(String when) => _t('Kartu berikutnya: $when', 'Next card: $when', '下一张卡片：$when');
  String get practiceAll => _t('Latihan semua kartu', 'Practice all cards', '练习全部卡片');
  String get practiceHint => _t(
    'Mode latihan: jadwal ulang tidak berubah.',
    'Practice mode: review schedule is not changed.',
    '练习模式：不会更改复习计划。',
  );
  String get sessionDone => _t('Sesi selesai', 'Session complete', '学习完成');
  String sessionDoneBody(int n) => _t(
    'Kerja bagus! $n kartu sudah dinilai.',
    n == 1 ? 'Nice work! 1 card reviewed.' : 'Nice work! $n cards reviewed.',
    '干得漂亮！已复习 $n 张卡片。',
  );
  String get finish => _t('Selesai', 'Done', '完成');

  // ---------- Catatan ----------
  String get notes => _t('Notes', 'Notes', '笔记');
  String get addNote => _t('Tambah catatan', 'Add note', '添加笔记');
  String get noNotes => _t('Belum ada catatan.', 'No notes yet.', '暂无笔记。');
  String get noNotesMatch => _t('Tidak ada catatan untuk mata kuliah ini.', 'No notes for this course.', '该课程下暂无笔记。');
  String get note => _t('Catatan', 'Note', '笔记');
  String get newNote => _t('Catatan Baru', 'New Note', '新建笔记');
  String get pinNote => _t('Sematkan catatan', 'Pin note', '置顶笔记');
  String get unpinNote => _t('Lepas sematan', 'Unpin note', '取消置顶');
  String get deleteNoteTitle => _t('Hapus catatan?', 'Delete note?', '删除笔记？');
  String deleteNoteBody(String title) => _t(
    'Catatan "$title" akan dihapus permanen.',
    'The note "$title" will be deleted permanently.',
    '笔记“$title”将被永久删除。',
  );
  String get noteTitleHint => _t('Judul catatan', 'Note title', '笔记标题');
  String get startWriting => _t('Mulai menulis…', 'Start writing…', '开始输入内容…');
  String get justNow => _t('Baru saja', 'Just now', '刚刚');
  String editedMinutes(int n) => _t(
    'Diubah $n menit lalu',
    n == 1 ? 'Edited 1 minute ago' : 'Edited $n minutes ago',
    '$n 分钟前编辑',
  );
  String editedHours(int n) => _t(
    'Diubah $n jam lalu',
    n == 1 ? 'Edited 1 hour ago' : 'Edited $n hours ago',
    '$n 小时前编辑',
  );
  String get yesterday => _t('Kemarin', 'Yesterday', '昨天');
  String get tomorrow => _t('Besok', 'Tomorrow', '明天');

  // ---------- Lampiran catatan ----------
  String get attachments => _t('Lampiran', 'Attachments', '附件');
  String get attachmentsHint => _t(
    'Foto, PDF, Word, PPT, Excel, dan file lain.',
    'Photos, PDF, Word, PPT, Excel and other files.',
    '支持图片、PDF、Word、PPT、Excel 等文件。',
  );
  String get addAttachment => _t('Tambah', 'Add', '添加');
  String get attachPhotoGallery => _t('Foto dari galeri', 'Photo from gallery', '从相册选择图片');
  String get attachTakePhoto => _t('Ambil foto', 'Take a photo', '拍照');
  String get attachFile => _t('File (PDF, Word, PPT, Excel, dll.)', 'File (PDF, Word, PPT, Excel, etc.)', '文件（PDF、Word、PPT、Excel 等）');
  String get removeAttachment => _t('Hapus lampiran', 'Remove attachment', '移除附件');
  String get attachmentMissing => _t('File tidak ditemukan di perangkat ini', 'File not found on this device', '此设备上未找到该文件');
  String get cannotOpenFile => _t('Tidak ada aplikasi untuk membuka file ini.', 'No app can open this file.', '没有可打开此文件的应用。');
  String get attachmentAddFailed => _t('Gagal menambahkan lampiran.', 'Could not add the attachment.', '添加附件失败。');
  String attachmentTooLarge(String name, int maxMb) => _t(
    '"$name" lebih besar dari $maxMb MB.',
    '"$name" is larger than $maxMb MB.',
    '“$name”超过了 $maxMb MB 限制。',
  );
  String attachmentLimit(int max) => _t(
    'Maksimal $max lampiran per catatan.',
    'Up to $max attachments per note.',
    '每条笔记最多添加 $max 个附件。',
  );

  // ---------- Bentrok jadwal ----------
  String get scheduleConflictTitle => _t('Jadwal bentrok', 'Schedule conflict', '课程时间冲突');
  String scheduleConflictBody(String day, String list) => _t(
    'Pada hari $day, jam ini beririsan dengan:\n$list\n\nTetap simpan jadwal ini?',
    'On $day, these times overlap with:\n$list\n\nSave this schedule anyway?',
    '在$day，该时间段与以下课程冲突：\n$list\n\n仍要保存此课程吗？',
  );
  String get saveAnyway => _t('Tetap simpan', 'Save anyway', '仍然保存');
  String get changeSchedule => _t('Ubah jadwal', 'Change schedule', '修改时间');

  // ---------- Widget layar utama ----------
  String get widgetSignedOut => _t('Buka Catatin untuk masuk', 'Open Catatin to sign in', '打开 Catatin 以进入');
  String get widgetEmpty => _t('Tidak ada agenda 2 minggu ke depan', 'Nothing scheduled for the next 2 weeks', '未来两周暂无日程');
  String get widgetDue => _t('Tenggat', 'Due', '截止');

  // ---------- Profil & pengaturan ----------
  String get profile => _t('Profil', 'Profile', '个人资料');
  String get changePhoto => _t('Ganti foto', 'Change photo', '更换头像');
  String get rename => _t('Ubah nama', 'Change name', '修改名称');
  String get name => _t('Nama', 'Name', '名称');
  String get signOut => _t('Keluar', 'Sign out', '退出');
  String get signOutTitle => _t('Keluar dari Catatin?', 'Sign out of Catatin?', '退出 Catatin？');
  String get signOutBody => _t(
    'Datamu tetap tersimpan di perangkat ini. Tekan Mulai untuk masuk lagi.',
    'Your data stays on this device. Tap Start to sign in again.',
    '你的数据仍保留在此设备上，点击“开始使用”即可重新进入。',
  );
  String get signOutFailed => _t('Gagal keluar. Coba lagi.', 'Failed to sign out. Try again.', '退出失败，请重试。');
  String get defaultUserName => _t('Pengguna Catatin', 'Catatin User', 'Catatin 用户');
  String get sectionLearning => _t('Belajar', 'Learning', '学习');
  String get sectionPreferences => _t('Preferensi', 'Preferences', '偏好设置');
  String get sectionData => _t('Data & cadangan', 'Data & backup', '数据与备份');
  String get language => _t('Bahasa', 'Language', '语言');
  String get chooseLanguage => _t('Pilih bahasa', 'Choose language', '选择语言');

  // ---------- Tampilan ----------
  String get appearance => _t('Tampilan', 'Appearance', '外观');
  String get themeModeLabel => _t('Mode', 'Mode', '模式');
  String get themeSystem => _t('Sistem', 'System', '跟随系统');
  String get themeLight => _t('Terang', 'Light', '浅色');
  String get themeDark => _t('Gelap', 'Dark', '深色');
  String get accentColor => _t('Warna aksen', 'Accent color', '主题色');
  String accentName(String key) => switch (key) {
    'violet' => _t('Ungu', 'Violet', '紫色'),
    'blue' => _t('Biru', 'Blue', '蓝色'),
    'teal' => _t('Teal', 'Teal', '青色'),
    'green' => _t('Hijau', 'Green', '绿色'),
    'orange' => _t('Oranye', 'Orange', '橙色'),
    'pink' => _t('Merah muda', 'Pink', '粉色'),
    'red' => _t('Merah', 'Red', '红色'),
    _ => _t('Abu', 'Slate', '岩灰'),
  };

  // ---------- Notifikasi ----------
  String get notifications => _t('Notifikasi', 'Notifications', '通知');
  String get notificationsOn => _t('Aktif', 'On', '已开启');
  String get notificationsOff => _t('Nonaktif', 'Off', '已关闭');
  String get notificationsAll => _t('Izinkan notifikasi', 'Allow notifications', '允许通知');
  String get notificationsAllHint => _t(
    'Pengingat dijadwalkan di perangkat, tanpa internet.',
    'Reminders are scheduled on the device, offline.',
    '提醒在本地离线调度，无需联网。',
  );
  String get taskReminders => _t('Pengingat deadline tugas', 'Task deadline reminders', '任务截止提醒');
  String get taskRemindersHint => _t(
    'Kirim pengingat sebelum deadline tugas yang belum selesai.',
    'Remind me before unfinished tasks are due.',
    '在未完成任务截止前发送提醒。',
  );
  String get classReminders => _t('Pengingat jadwal kuliah', 'Class schedule reminders', '上课提醒');
  String get classRemindersHint => _t(
    'Kirim pengingat setiap minggu sebelum kelas dimulai.',
    'Remind me every week before a class starts.',
    '每周上课前发送提醒。',
  );
  String get remindBefore => _t('Ingatkan sebelum', 'Remind me before', '提前提醒');
  String leadTime(int minutes) {
    if (minutes == 0) return _t('Tepat waktu', 'On time', '准时');
    if (minutes % 1440 == 0) {
      final d = minutes ~/ 1440;
      return _t('$d hari', d == 1 ? '1 day' : '$d days', '$d 天');
    }
    if (minutes % 60 == 0) {
      final h = minutes ~/ 60;
      return _t('$h jam', h == 1 ? '1 hour' : '$h hours', '$h 小时');
    }
    return _t('$minutes menit', '$minutes minutes', '$minutes 分钟');
  }

  String get testNotification => _t('Kirim notifikasi uji', 'Send a test notification', '发送测试通知');
  String get testNotificationTitle => _t('Notifikasi Catatin aktif', 'Catatin notifications are on', 'Catatin 通知已开启');
  String get testNotificationBody => _t(
    'Pengingat tugas dan kelas akan muncul seperti ini.',
    'Task and class reminders will look like this.',
    '任务和课程提醒将会以此样式显示。',
  );
  String get testNotificationSent => _t('Notifikasi uji dikirim.', 'Test notification sent.', '测试通知已发送。');
  String get permissionDenied => _t(
    'Izin notifikasi ditolak. Aktifkan lewat Pengaturan Android.',
    'Notification permission denied. Enable it in Android Settings.',
    '通知权限被拒绝，请在系统设置中开启。',
  );
  String scheduledCount(int n) => _t(
    '$n pengingat terjadwal',
    n == 1 ? '1 reminder scheduled' : '$n reminders scheduled',
    '已安排 $n 条提醒',
  );
  String get channelTasks => _t('Deadline tugas', 'Task deadlines', '任务截止时间');
  String get channelTasksDesc => _t('Pengingat sebelum deadline tugas', 'Reminders before task deadlines', '任务截止前的提醒');
  String get channelClasses => _t('Jadwal kuliah', 'Class schedule', '课程表');
  String get channelClassesDesc => _t('Pengingat sebelum kelas dimulai', 'Reminders before classes start', '上课前的提醒');
  String taskReminderTitle(String title) => _t('Deadline: $title', 'Due: $title', '截止提醒：$title');
  String taskReminderBody(int minutes, String due, String? course) {
    final when = minutes == 0
        ? _t('Deadline sekarang', 'Due now', '现在截止')
        : _t('${leadTime(minutes)} lagi', 'in ${leadTime(minutes)}', '${leadTime(minutes)}后截止');
    return [when, due, ?course].join(' · ');
  }

  String classReminderTitle(String name) => _t('Kelas: $name', 'Class: $name', '课程：$name');
  String classReminderBody(int minutes, String time, String? room) {
    final when = minutes == 0
        ? _t('Dimulai sekarang', 'Starting now', '即将开始')
        : _t('Mulai ${leadTime(minutes)} lagi', 'Starts in ${leadTime(minutes)}', '${leadTime(minutes)}后开始');
    return [when, time, ?room].join(' · ');
  }

  // ---------- Ringkasan belajar ----------
  String get progress => _t('Ringkasan Belajar', 'Learning Summary', '学习总结');
  String get progressMenu => _t('Ringkasan belajar', 'Learning summary', '学习总结');
  String get progressMenuHint => _t(
    'Streak, kartu dipelajari, dan progres tugas',
    'Streak, cards studied, and task progress',
    '连续学习天数、已学卡片和任务进度',
  );
  String get streakLabel => _t('STREAK BELAJAR', 'STUDY STREAK', '连续学习');
  String streakDays(int n) => _t(
    '$n hari berturut-turut',
    n == 1 ? '1 day in a row' : '$n days in a row',
    '已连续学习 $n 天',
  );
  String get streakZero => _t('Belum ada streak', 'No streak yet', '暂无连续记录');
  String get streakHintZero => _t(
    'Belajar flashcard atau selesaikan tugas hari ini untuk memulai.',
    'Study flashcards or finish a task today to start one.',
    '今天学习闪卡或完成一项任务即可开启连续记录。',
  );
  String get streakHintKeep => _t(
    'Pertahankan dengan belajar lagi hari ini.',
    'Keep it going by studying again today.',
    '今天继续学习以保持连续记录。',
  );
  String get streakHintDone => _t('Hari ini sudah tercatat. Mantap!', 'Today is already counted. Nice!', '今日已打卡，继续保持！');
  String get thisWeek => _t('7 hari terakhir', 'Last 7 days', '最近 7 天');
  String get cardsStudied => _t('Kartu dipelajari', 'Cards studied', '已学卡片');
  String get studyMinutes => _t('Menit belajar', 'Study minutes', '学习分钟');
  String get studySessions => _t('Sesi belajar', 'Study sessions', '学习次数');
  String get tasksCompleted => _t('Tugas selesai', 'Tasks completed', '已完成任务');
  String get cardsPerDay => _t('Kartu dipelajari per hari', 'Cards studied per day', '每日学习卡片数');
  String get taskProgress => _t('Progres tugas', 'Task progress', '任务进度');
  String tasksDoneOf(int done, int total) => _t(
    '$done dari $total tugas selesai',
    '$done of $total tasks done',
    '已完成 $done / $total 项任务',
  );
  String get perCourse => _t('Per mata kuliah', 'By course', '按课程统计');
  String get noCourseLabel => _t('Tanpa mata kuliah', 'No course', '未关联课程');
  String courseStats(int cards, int studied, int notes) => _t(
    '$cards kartu · $studied kali dipelajari · $notes catatan',
    '$cards cards · studied $studied times · $notes notes',
    '$cards 张卡片 · 学习 $studied 次 · $notes 条笔记',
  );
  String get attendanceSafe => _t('Absensi aman', 'Attendance OK', '考勤正常');
  String get attendanceLimit => _t('Batas absensi tercapai', 'Absence limit reached', '已达缺勤上限');
  String get progressEmpty => _t(
    'Belum ada aktivitas. Mulai belajar flashcard atau selesaikan tugas.',
    'No activity yet. Start studying flashcards or finish some tasks.',
    '暂无学习记录，开始复习闪卡或完成任务吧。',
  );
  String get overviewTotals => _t('Total data', 'Totals', '数据总览');
  String get totalTasks => _t('Tugas', 'Tasks', '任务');
  String get totalCards => _t('Kartu', 'Cards', '卡片');
  String get totalNotes => _t('Catatan', 'Notes', '笔记');
  String get totalCourses => _t('Matkul', 'Courses', '课程');

  // ---------- Pencarian ----------
  String get searchHint => _t(
    'Cari tugas, matkul, kartu, catatan…',
    'Search tasks, courses, cards, notes…',
    '搜索任务、课程、卡片、笔记…',
  );
  String get searchEmptyPrompt => _t(
    'Ketik untuk mencari di semua data.',
    'Type to search across all your data.',
    '输入关键词搜索全部内容。',
  );
  String get searchNoResults => _t('Tidak ada hasil.', 'No results.', '未找到相关结果。');
  String resultCount(int n) => _t('$n hasil', n == 1 ? '1 result' : '$n results', '共 $n 条结果');
  String get clearSearch => _t('Hapus pencarian', 'Clear search', '清除搜索');
  String get filterCourse => _t('Filter mata kuliah', 'Filter by course', '按课程筛选');
  String get typeTasks => _t('Tugas', 'Tasks', '任务');
  String get typeCourses => _t('Matkul', 'Courses', '课程');
  String get typeCards => _t('Kartu', 'Cards', '卡片');
  String get typeNotes => _t('Catatan', 'Notes', '笔记');
  String get answer => _t('Jawaban', 'Answer', '答案');
  String get close => _t('Tutup', 'Close', '关闭');

  // ---------- Cadangan ----------
  String get exportData => _t('Ekspor data (JSON)', 'Export data (JSON)', '导出数据 (JSON)');
  String get exportDataHint => _t(
    'Simpan cadangan untuk dipindah ke HP lain',
    'Save a backup to move to another phone',
    '保存备份以便迁移到其他手机',
  );
  String get importData => _t('Impor data (JSON)', 'Import data (JSON)', '导入数据 (JSON)');
  String get importDataHint => _t(
    'Pulihkan dari file cadangan Catatin',
    'Restore from a Catatin backup file',
    '从 Catatin 备份文件恢复数据',
  );
  String get exportSuccess => _t('Cadangan berhasil disimpan.', 'Backup saved.', '备份已保存。');
  String get exportFailed => _t('Gagal mengekspor data.', 'Failed to export data.', '导出数据失败。');
  String get importConfirmTitle => _t('Ganti data dengan cadangan?', 'Replace data with the backup?', '用备份替换当前数据？');
  String importConfirmBody(String summary) => _t(
    'Semua data di perangkat ini akan diganti dengan isi cadangan:\n$summary',
    'All data on this device will be replaced with the backup contents:\n$summary',
    '此设备上的所有数据将被替换为备份内容：\n$summary',
  );
  String get importConfirm => _t('Ganti data', 'Replace data', '替换数据');
  String get importSuccess => _t('Data berhasil dipulihkan.', 'Data restored.', '数据恢复成功。');
  String get importFailed => _t('Gagal mengimpor data.', 'Failed to import data.', '导入数据失败。');
  String get importInvalid => _t(
    'File bukan cadangan Catatin yang valid.',
    'This file is not a valid Catatin backup.',
    '该文件不是有效的 Catatin 备份。',
  );
  String get importTooNew => _t(
    'Cadangan dibuat oleh versi Catatin yang lebih baru. Perbarui aplikasi dulu.',
    'This backup was made by a newer Catatin version. Update the app first.',
    '此备份由更新版本的 Catatin 创建，请先更新应用。',
  );
  String backupSummary(int tasks, int courses, int cards, int notes) => _t(
    '$tasks tugas, $courses mata kuliah, $cards kartu, $notes catatan',
    '$tasks tasks, $courses courses, $cards cards, $notes notes',
    '$tasks 项任务，$courses 门课程，$cards 张卡片，$notes 条笔记',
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