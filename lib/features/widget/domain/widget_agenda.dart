import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../calendar/domain/calendar_entries.dart';
import '../../courses/domain/course.dart';
import '../../tasks/domain/task.dart';

/// Berapa hari ke depan yang dikirim ke widget (termasuk hari ini).
const widgetHorizonDays = 14;

/// Batas jumlah tugas terlambat dan total acara yang dikirim.
const widgetMaxOverdue = 10;
const widgetMaxEvents = 80;

enum WidgetEventKind { course, task }

/// Satu baris agenda di widget: satu kemunculan kelas, atau satu tugas ber-tenggat.
@immutable
class WidgetEvent {
  const WidgetEvent({
    required this.kind,
    required this.id,
    required this.title,
    required this.start,
    this.end,
    required this.color,
    this.room,
  });

  final WidgetEventKind kind;
  final String id;
  final String title;

  /// Jam mulai kelas, atau tenggat tugas (waktu lokal).
  final DateTime start;

  /// Jam selesai kelas; null untuk tugas.
  final DateTime? end;

  /// Warna penanda (ARGB).
  final int color;
  final String? room;

  Map<String, Object> toJson() => {
    'k': kind == WidgetEventKind.task ? 't' : 'c',
    'id': id,
    'title': title,
    's': start.millisecondsSinceEpoch,
    'e': end?.millisecondsSinceEpoch ?? 0,
    'c': color,
    'r': room ?? '',
  };
}

/// Semua yang dibutuhkan widget agenda Android. Sisi native menyusun
/// pengelompokan hari ("Hari ini", "Besok", "Terlambat") sendiri setiap kali
/// widget digambar, jadi isinya tetap benar walau aplikasi tertutup; yang
/// dikirim dari sini hanya data mentah + teks label sesuai bahasa.
@immutable
class WidgetAgenda {
  const WidgetAgenda({
    required this.events,
    required this.todayLabel,
    required this.tomorrowLabel,
    required this.overdueLabel,
    required this.dueLabel,
    required this.emptyLabel,
    required this.localeCode,
    required this.accentLight,
    required this.accentDark,
  });

  final List<WidgetEvent> events;
  final String todayLabel;
  final String tomorrowLabel;
  final String overdueLabel;
  final String dueLabel;
  final String emptyLabel;

  /// Kode bahasa untuk nama hari/bulan (`id` atau `en`).
  final String localeCode;

  /// Warna aksen (ARGB) untuk mode terang dan gelap.
  final int accentLight;
  final int accentDark;

  /// Pasangan kunci → nilai yang disimpan untuk dibaca widget native.
  Map<String, String> toData() => {
    'w_events': jsonEncode([for (final e in events) e.toJson()]),
    'w_today': todayLabel,
    'w_tomorrow': tomorrowLabel,
    'w_overdue': overdueLabel,
    'w_due': dueLabel,
    'w_empty': emptyLabel,
    'w_locale': localeCode,
    'w_accent_light': '$accentLight',
    'w_accent_dark': '$accentDark',
  };

  @override
  bool operator ==(Object other) => other is WidgetAgenda && mapEquals(other.toData(), toData());

  @override
  int get hashCode => Object.hashAll(toData().entries.map((e) => Object.hash(e.key, e.value)));
}

int _accent(int seed, Brightness b) => CatatinColors.from(seed, b).primary.toARGB32();

WidgetAgenda _make(S s, int seed, List<WidgetEvent> events, String emptyLabel) => WidgetAgenda(
  events: events,
  todayLabel: s.today,
  tomorrowLabel: s.tomorrow,
  overdueLabel: s.overdue,
  dueLabel: s.widgetDue,
  emptyLabel: emptyLabel,
  localeCode: s.lang.code,
  accentLight: _accent(seed, Brightness.light),
  accentDark: _accent(seed, Brightness.dark),
);

/// Widget saat belum masuk: tanpa data pribadi.
WidgetAgenda signedOutWidgetAgenda({required S s, required int accentSeed}) =>
    _make(s, accentSeed, const [], s.widgetSignedOut);

/// Susun agenda widget dari data saat ini. Murni (tanpa efek samping) agar mudah dites.
///
/// - Kelas: setiap kemunculan mingguan dalam [widgetHorizonDays] hari ke depan
///   (yang hari ini dan sudah selesai dilewati).
/// - Tugas: yang belum selesai dan punya tenggat. Yang terlambat ikut (paling
///   baru [widgetMaxOverdue]); yang akan datang sampai batas hari ke depan.
WidgetAgenda buildWidgetAgenda({
  required List<Task> tasks,
  required List<Course> courses,
  required DateTime now,
  required S s,
  required int accentSeed,
}) {
  final events = <WidgetEvent>[];

  for (var i = 0; i < widgetHorizonDays; i++) {
    final day = DateTime(now.year, now.month, now.day + i);
    for (final c in courses) {
      if (c.dayOfWeek != day.weekday) continue;
      final start = DateTime(day.year, day.month, day.day, 0, c.startMinute);
      final end = DateTime(day.year, day.month, day.day, 0, c.endMinute);
      if (!end.isAfter(now)) continue;
      events.add(
        WidgetEvent(
          kind: WidgetEventKind.course,
          id: c.id,
          title: c.name,
          start: start,
          end: end,
          color: c.color,
          room: (c.room ?? '').trim().isEmpty ? null : c.room!.trim(),
        ),
      );
    }
  }

  final limit = DateTime(now.year, now.month, now.day + widgetHorizonDays);
  final dated = [
    for (final t in tasks)
      if (!t.isDone && t.dueAt != null) t,
  ];
  final overdue = dated.where((t) => t.dueAt!.isBefore(now)).toList()..sort((a, b) => b.dueAt!.compareTo(a.dueAt!));
  final upcoming = dated.where((t) => !t.dueAt!.isBefore(now) && t.dueAt!.isBefore(limit));
  for (final t in [...overdue.take(widgetMaxOverdue), ...upcoming]) {
    events.add(
      WidgetEvent(kind: WidgetEventKind.task, id: t.id, title: t.title, start: t.dueAt!, color: taskMarkerColor),
    );
  }

  events.sort((a, b) => a.start.compareTo(b.start));
  return _make(s, accentSeed, events.take(widgetMaxEvents).toList(), s.widgetEmpty);
}
