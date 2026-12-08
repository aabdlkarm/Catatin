import 'course.dart';

/// Mata kuliah lain di hari yang sama yang jamnya beririsan dengan [draft],
/// urut jam mulai.
///
/// Jam yang hanya bersambung (selesai 09.40, lainnya mulai 09.40) bukan bentrok.
/// [excludeId] = matkul yang sedang diubah, supaya tidak dianggap bentrok
/// dengan dirinya sendiri.
///
/// Hasilnya hanya untuk peringatan: pengguna tetap boleh menyimpan.
List<Course> findCourseConflicts(CourseDraft draft, Iterable<Course> courses, {String? excludeId}) {
  final found = [
    for (final c in courses)
      if (c.id != excludeId &&
          c.dayOfWeek == draft.dayOfWeek &&
          draft.startMinute < c.endMinute &&
          c.startMinute < draft.endMinute)
        c,
  ]..sort((a, b) => a.startMinute.compareTo(b.startMinute));
  return found;
}
