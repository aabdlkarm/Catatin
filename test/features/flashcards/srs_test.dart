import 'package:catatin_app/features/flashcards/domain/flashcard.dart';
import 'package:catatin_app/features/flashcards/domain/srs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 7, 15, 30);

  test('kartu baru langsung jatuh tempo', () {
    const s = CardSchedule();
    expect(s.isNew, isTrue);
    expect(s.isDue(now), isTrue);
  });

  test('Ingat berturut-turut: 1 → 3 → jeda × kemudahan, jatuh tempo di awal hari', () {
    var s = const CardSchedule().review(ReviewGrade.good, now);
    expect((s.intervalDays, s.reps, s.dueAt), (1, 1, DateTime(2026, 12, 8)));
    expect(s.isDue(now), isFalse);
    expect(s.isDue(DateTime(2026, 12, 8)), isTrue);

    s = s.review(ReviewGrade.good, DateTime(2026, 12, 8, 9));
    expect((s.intervalDays, s.reps, s.dueAt), (3, 2, DateTime(2026, 12, 11)));

    s = s.review(ReviewGrade.good, DateTime(2026, 12, 11, 9));
    expect((s.intervalDays, s.reps, s.ease), (8, 3, 2.5)); // round(3 × 2.5)
  });

  test('Ragu: jeda lebih pendek dan kemudahan turun', () {
    final first = const CardSchedule().review(ReviewGrade.hard, now);
    expect((first.intervalDays, first.ease), (1, 2.35));

    const grown = CardSchedule(intervalDays: 10, reps: 3, ease: 2.5);
    final s = grown.review(ReviewGrade.hard, now);
    expect((s.intervalDays, s.reps, s.ease), (12, 4, 2.35));
  });

  test('Lupa: ulangan direset, lapses bertambah, muncul lagi 10 menit kemudian', () {
    const grown = CardSchedule(intervalDays: 10, reps: 3, ease: 2.5, lapses: 1);
    final s = grown.review(ReviewGrade.again, now);
    expect((s.intervalDays, s.reps, s.lapses, s.ease), (0, 0, 2, 2.3));
    expect(s.dueAt, now.add(const Duration(minutes: 10)));
    expect(s.isDue(now), isFalse);
    expect(s.isDue(now.add(const Duration(minutes: 10))), isTrue);
  });

  test('kemudahan tidak pernah di bawah batas minimum', () {
    var s = const CardSchedule();
    for (var k = 0; k < 20; k++) {
      s = s.review(ReviewGrade.again, now);
    }
    expect(s.ease, CardSchedule.minEase);
  });

  test('urutan antrean: jatuh tempo terlama dulu, kartu baru terakhir', () {
    final a = CardSchedule(dueAt: DateTime(2026, 12, 5));
    final b = CardSchedule(dueAt: DateTime(2026, 12, 1));
    const fresh = CardSchedule();
    final list = [fresh, a, b]..sort(compareDue);
    expect(list, [b, a, fresh]);
  });

  test('JSON: data lama tanpa kolom jadwal = kartu baru; bolak-balik utuh', () {
    final old = Flashcard.fromJson({
      'id': 'f1',
      'front': 'Q',
      'back': 'A',
      'created_at': '2026-11-01T00:00:00.000Z',
    });
    expect(old.schedule.isNew, isTrue);
    expect(old.schedule.ease, CardSchedule.defaultEase);
    expect(old.reviewedAt, isNull);

    final s = const CardSchedule().review(ReviewGrade.good, now);
    final back = CardSchedule.fromJson(s.toJson());
    expect((back.dueAt, back.intervalDays, back.ease, back.reps, back.lapses), (
      s.dueAt,
      s.intervalDays,
      s.ease,
      s.reps,
      s.lapses,
    ));
  });
}
