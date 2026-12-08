import 'dart:convert';

import 'package:catatin_app/core/l10n/strings.dart';
import 'package:catatin_app/features/courses/domain/course.dart';
import 'package:catatin_app/features/tasks/domain/task.dart';
import 'package:catatin_app/features/widget/data/home_widget_gateway.dart';
import 'package:catatin_app/features/widget/domain/widget_agenda.dart';
import 'package:catatin_app/features/widget/domain/widget_links.dart';
import 'package:flutter_test/flutter_test.dart';

// Senin, 23 Nov 2026, 10:00.
final now = DateTime(2026, 11, 23, 10);
const seed = 0xFF6C52E7;

Task task(String id, String title, DateTime? due, {bool done = false}) =>
    Task(id: id, title: title, dueAt: due, isDone: done, createdAt: DateTime(2026, 11, 1));

Course course(String name, int day, int start, int end, {String? room}) =>
    Course(id: name, name: name, room: room, dayOfWeek: day, startMinute: start, endMinute: end, color: 0xFF2D6DD1);

class FakeGateway implements HomeWidgetGateway {
  final sent = <Map<String, String>>[];

  @override
  Future<void> publish(Map<String, String> data) async => sent.add(data);
}

void main() {
  WidgetAgenda build(List<Task> tasks, List<Course> courses, {S s = S.id}) =>
      buildWidgetAgenda(tasks: tasks, courses: courses, now: now, s: s, accentSeed: seed);

  test('tanpa data: tidak ada acara, label kosong dari bahasa aktif', () {
    final w = build([], []);
    expect(w.events, isEmpty);
    expect(w.emptyLabel, S.id.widgetEmpty);
    expect(w.todayLabel, 'Hari ini');
    expect(w.localeCode, 'id');
  });

  test('kelas diulang tiap minggu selama 14 hari; yang sudah selesai hari ini dilewati', () {
    final w = build([], [
      course('Pagi', 1, 7 * 60, 9 * 60), // Senin, selesai 09:00 (< 10:00)
      course('Siang', 1, 13 * 60, 14 * 60 + 40, room: ' R.201 '),
      course('Besok', 2, 8 * 60, 9 * 60),
    ]);
    expect(w.events.map((e) => e.title), ['Siang', 'Besok', 'Pagi', 'Siang', 'Besok']);
    expect(w.events.first.start, DateTime(2026, 11, 23, 13));
    expect(w.events.first.end, DateTime(2026, 11, 23, 14, 40));
    expect(w.events.first.room, 'R.201');
    expect(w.events[2].start, DateTime(2026, 11, 30, 7)); // Senin berikutnya
    expect(w.events.every((e) => e.kind == WidgetEventKind.course), isTrue);
  });

  test('kelas yang sedang berlangsung tetap tampil', () {
    final w = build([], [course('Berjalan', 1, 9 * 60, 11 * 60)]);
    expect(w.events.first.start, DateTime(2026, 11, 23, 9));
  });

  test('tugas: terlambat ikut, selesai/tanpa tenggat/terlalu jauh tidak', () {
    final w = build([
      task('1', 'Terlambat', DateTime(2026, 11, 22, 9)),
      task('2', 'Besok', DateTime(2026, 11, 24, 9)),
      task('3', 'Tanpa tenggat', null),
      task('4', 'Selesai', DateTime(2026, 11, 24), done: true),
      task('5', 'Terlalu jauh', DateTime(2026, 12, 7, 9)), // hari ke-15
      task('6', 'Batas', DateTime(2026, 12, 6, 23, 59)), // hari ke-14
    ], []);
    expect(w.events.map((e) => e.title), ['Terlambat', 'Besok', 'Batas']);
    expect(w.events.every((e) => e.kind == WidgetEventKind.task), isTrue);
  });

  test('tugas terlambat dibatasi yang paling baru', () {
    final tasks = [for (var i = 1; i <= 15; i++) task('t$i', 'T$i', now.subtract(Duration(hours: i)))];
    final w = build(tasks, []);
    expect(w.events.length, widgetMaxOverdue);
    expect(w.events.map((e) => e.id), contains('t1'));
    expect(w.events.map((e) => e.id), isNot(contains('t15')));
  });

  test('acara tercampur diurutkan menurut waktu', () {
    final w = build([task('1', 'Tugas', DateTime(2026, 11, 23, 12))], [course('Siang', 1, 13 * 60, 14 * 60)]);
    expect(w.events.map((e) => e.title).take(2), ['Tugas', 'Siang']);
  });

  test('toData: JSON acara bisa dibaca kembali, kunci tetap lengkap', () {
    final data = build(
      [task('1', 'Tugas', DateTime(2026, 11, 24, 9))],
      [course('Siang', 1, 13 * 60, 14 * 60)],
      s: S.en,
    ).toData();
    expect(
      data.keys,
      containsAll([
        'w_events',
        'w_today',
        'w_tomorrow',
        'w_overdue',
        'w_due',
        'w_empty',
        'w_locale',
        'w_accent_light',
        'w_accent_dark',
      ]),
    );
    expect(data['w_locale'], 'en');
    expect(data['w_due'], 'Due');
    final list = jsonDecode(data['w_events']!) as List;
    final task0 = list.cast<Map<String, dynamic>>().firstWhere((e) => e['k'] == 't');
    expect(task0['id'], '1');
    expect(task0['s'], DateTime(2026, 11, 24, 9).millisecondsSinceEpoch);
    expect(task0['e'], 0);
    final c0 = list.cast<Map<String, dynamic>>().firstWhere((e) => e['k'] == 'c');
    expect(c0['e'], DateTime(2026, 11, 23, 14).millisecondsSinceEpoch);
  });

  test('belum masuk: tanpa data pribadi', () {
    final w = signedOutWidgetAgenda(s: S.id, accentSeed: seed);
    expect(w.events, isEmpty);
    expect(w.emptyLabel, S.id.widgetSignedOut);
  });

  test('WidgetSync hanya mengirim bila isi berubah', () async {
    final gw = FakeGateway();
    final sync = WidgetSync(gw);
    await sync.sync(null);
    await sync.sync(build([task('1', 'A', DateTime(2026, 11, 24, 9))], []));
    await sync.sync(build([task('1', 'A', DateTime(2026, 11, 24, 9))], []));
    expect(gw.sent.length, 1);
    await sync.sync(build([], []));
    expect(gw.sent.length, 2);
  });

  group('tautan widget', () {
    String? route(String u) => widgetLinkToRoute(Uri.parse(u));

    test('rute yang dikenal', () {
      expect(route('catatin://widget/new-task'), '/tasks/new');
      expect(route('catatin://widget/task/abc123'), '/tasks');
      expect(route('catatin://widget/course/xyz'), '/calendar/courses');
      expect(route('catatin://widget/calendar'), '/calendar');
    });

    test('tautan asing, kosong, atau tanpa id', () {
      expect(widgetLinkToRoute(null), isNull);
      expect(route('https://widget/new-task'), isNull);
      expect(route('catatin://lain/new-task'), isNull);
      expect(route('catatin://widget/'), isNull);
      expect(route('catatin://widget/aneh'), isNull);
      expect(route('catatin://widget/task'), '/tasks');
      expect(route('catatin://widget/course'), '/calendar/courses');
    });

    test('id pada tautan tugas dan matkul diabaikan (tidak membuka form ubah)', () {
      expect(route('catatin://widget/task/a%2Fb'), '/tasks');
      expect(route('catatin://widget/course/a%2Fb'), '/calendar/courses');
    });
  });
}