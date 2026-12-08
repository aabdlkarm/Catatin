import 'dart:math' as math;

import '../../../core/validation.dart';

const dayNames = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

/// 8 pilihan warna (ARGB), PRD redesign §3.2. Default = pertama.
const courseColors = <int>[
  0xFF6C52E7, // ungu
  0xFF2D6DD1, // biru
  0xFFD43D3B, // merah
  0xFFCF23B3, // magenta
  0xFFF0A92B, // kuning
  0xFF188459, // hijau
  0xFF108091, // teal
  0xFFD43F0F, // oranye
];

/// Warna teks/ikon (ARGB) di atas [argb]: putih jika kontras WCAG putih ≥ 4.5:1,
/// selain itu `textPrimary`.
int foregroundOn(int argb) {
  double channel(int shift) {
    final v = ((argb >> shift) & 0xFF) / 255;
    return v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  }

  final l = 0.2126 * channel(16) + 0.7152 * channel(8) + 0.0722 * channel(0);
  return 1.05 / (l + 0.05) >= 4.5 ? 0xFFFFFFFF : 0xFF1C1A33;
}

class Course {
  const Course({
    required this.id,
    required this.name,
    this.lecturer,
    this.room,
    required this.dayOfWeek,
    required this.startMinute,
    required this.endMinute,
    required this.color,
    this.absentCount = 0,
    this.maxAbsences,
  });

  final String id;
  final String name;
  final String? lecturer;
  final String? room;

  /// 1 = Senin … 7 = Minggu.
  final int dayOfWeek;

  /// Menit sejak tengah malam.
  final int startMinute;
  final int endMinute;
  final int color;

  /// Jumlah ketidakhadiran (tidak masuk).
  final int absentCount;

  /// Batas maksimal ketidakhadiran (opsional).
  final int? maxAbsences;

  /// Sisa jatah tidak masuk sebelum mencapai batas (null jika tanpa batas).
  int? get remainingAbsences => maxAbsences == null ? null : maxAbsences! - absentCount;

  /// True jika batas absensi sudah tercapai atau terlampaui.
  bool get isAbsenceLimitReached => maxAbsences != null && absentCount >= maxAbsences!;

  /// True jika jatah tidak masuk tinggal 1 kali lagi sebelum mencapai batas.
  bool get isAttendanceWarning =>
      maxAbsences != null && maxAbsences! > 0 && absentCount == maxAbsences! - 1;

  factory Course.fromJson(Map<String, dynamic> j) => Course(
    id: j['id'] as String,
    name: j['name'] as String,
    lecturer: j['lecturer'] as String?,
    room: j['room'] as String?,
    dayOfWeek: (j['day_of_week'] as num).toInt(),
    startMinute: (j['start_minute'] as num).toInt(),
    endMinute: (j['end_minute'] as num).toInt(),
    color: (j['color'] as num).toInt().toUnsigned(32),
    absentCount: (j['absent_count'] as num?)?.toInt() ?? 0,
    maxAbsences: (j['max_absences'] as num?)?.toInt(),
  );

  CourseDraft toDraft() => CourseDraft(
    name: name,
    lecturer: lecturer,
    room: room,
    dayOfWeek: dayOfWeek,
    startMinute: startMinute,
    endMinute: endMinute,
    color: color,
    absentCount: absentCount,
    maxAbsences: maxAbsences,
  );

  @override
  bool operator ==(Object other) =>
      other is Course &&
          other.id == id &&
          other.name == name &&
          other.lecturer == lecturer &&
          other.room == room &&
          other.dayOfWeek == dayOfWeek &&
          other.startMinute == startMinute &&
          other.endMinute == endMinute &&
          other.color == color &&
          other.absentCount == absentCount &&
          other.maxAbsences == maxAbsences;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    lecturer,
    room,
    dayOfWeek,
    startMinute,
    endMinute,
    color,
    absentCount,
    maxAbsences,
  );
}

class CourseDraft {
  const CourseDraft({
    required this.name,
    this.lecturer,
    this.room,
    required this.dayOfWeek,
    required this.startMinute,
    required this.endMinute,
    required this.color,
    this.absentCount = 0,
    this.maxAbsences,
  });

  final String name;
  final String? lecturer;
  final String? room;
  final int dayOfWeek;
  final int startMinute;
  final int endMinute;
  final int color;
  final int absentCount;
  final int? maxAbsences;

  CourseDraft copyWith({
    String? name,
    String? lecturer,
    String? room,
    int? dayOfWeek,
    int? startMinute,
    int? endMinute,
    int? color,
    int? absentCount,
    int? maxAbsences,
  }) => CourseDraft(
    name: name ?? this.name,
    lecturer: lecturer ?? this.lecturer,
    room: room ?? this.room,
    dayOfWeek: dayOfWeek ?? this.dayOfWeek,
    startMinute: startMinute ?? this.startMinute,
    endMinute: endMinute ?? this.endMinute,
    color: color ?? this.color,
    absentCount: absentCount ?? this.absentCount,
    maxAbsences: maxAbsences ?? this.maxAbsences,
  );

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'lecturer': nullIfBlank(lecturer),
    'room': nullIfBlank(room),
    'day_of_week': dayOfWeek,
    'start_minute': startMinute,
    'end_minute': endMinute,
    'color': color.toSigned(32),
    'absent_count': absentCount,
    'max_absences': maxAbsences,
  };
}