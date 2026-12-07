/// Pengulangan berjarak (spaced repetition) versi sederhana dari SM-2.
///
/// Setiap kartu punya jadwal: kapan jatuh tempo, jeda terakhir (hari),
/// faktor kemudahan, jumlah ulangan berhasil berturut-turut, dan berapa kali lupa.
/// Setelah kartu dibalik, pengguna menilai ingatannya: Lupa, Ragu, atau Ingat.
library;

enum ReviewGrade { again, hard, good }

class CardSchedule {
  const CardSchedule({this.dueAt, this.intervalDays = 0, this.ease = defaultEase, this.reps = 0, this.lapses = 0});

  static const defaultEase = 2.5;
  static const minEase = 1.3;

  /// Kartu yang dinilai Lupa muncul lagi setelah jeda ini.
  static const relearnDelay = Duration(minutes: 10);

  /// Waktu lokal. null = kartu baru (belum pernah diulang), langsung jatuh tempo.
  final DateTime? dueAt;
  final int intervalDays;
  final double ease;

  /// Ulangan berhasil berturut-turut; kembali ke 0 saat Lupa.
  final int reps;
  final int lapses;

  bool get isNew => dueAt == null;

  bool isDue(DateTime now) => dueAt == null || !dueAt!.isAfter(now);

  /// Jadwal baru setelah dinilai [grade] pada [now].
  CardSchedule review(ReviewGrade grade, DateTime now) {
    switch (grade) {
      case ReviewGrade.again:
        return CardSchedule(
          dueAt: now.add(relearnDelay),
          intervalDays: 0,
          ease: _clampEase(ease - 0.2),
          reps: 0,
          lapses: lapses + 1,
        );
      case ReviewGrade.hard:
        final days = reps == 0 ? 1 : _atLeastOne(intervalDays * 1.2);
        return _next(days, _clampEase(ease - 0.15), now);
      case ReviewGrade.good:
        final days = switch (reps) {
          0 => 1,
          1 => 3,
          _ => _atLeastOne(intervalDays * ease),
        };
        return _next(days, ease, now);
    }
  }

  CardSchedule _next(int days, double newEase, DateTime now) => CardSchedule(
    // Jatuh tempo di awal hari, jadi kartu siap sejak pagi.
    dueAt: DateTime(now.year, now.month, now.day + days),
    intervalDays: days,
    ease: newEase,
    reps: reps + 1,
    lapses: lapses,
  );

  static int _atLeastOne(double v) => v.round() < 1 ? 1 : v.round();

  static double _clampEase(double v) => v < minEase ? minEase : double.parse(v.toStringAsFixed(2));

  factory CardSchedule.fromJson(Map<String, dynamic> j) => CardSchedule(
    dueAt: j['due_at'] == null ? null : DateTime.parse(j['due_at'] as String).toLocal(),
    intervalDays: (j['interval_days'] as num?)?.toInt() ?? 0,
    ease: (j['ease'] as num?)?.toDouble() ?? defaultEase,
    reps: (j['reps'] as num?)?.toInt() ?? 0,
    lapses: (j['lapses'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'due_at': dueAt?.toUtc().toIso8601String(),
    'interval_days': intervalDays,
    'ease': ease,
    'reps': reps,
    'lapses': lapses,
  };
}

/// Urutan antrean belajar: kartu yang sudah lama jatuh tempo dulu, lalu kartu baru.
int compareDue(CardSchedule a, CardSchedule b) {
  if (a.dueAt == null && b.dueAt == null) return 0;
  if (a.dueAt == null) return 1;
  if (b.dueAt == null) return -1;
  return a.dueAt!.compareTo(b.dueAt!);
}
