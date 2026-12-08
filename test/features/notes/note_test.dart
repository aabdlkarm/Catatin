import 'package:catatin_app/features/notes/domain/note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson membaca updated_at sebagai lokal', () {
    final n = Note.fromJson({
      'id': 'n1',
      'title': 'A',
      'content': 'isi',
      'course_id': null,
      'updated_at': '2026-11-23T05:00:00Z',
    });
    expect(n.updatedAt, DateTime.utc(2026, 11, 23, 5).toLocal());
    expect(n.content, 'isi');
  });

  test('toJson trim judul, isi tidak di-trim', () {
    expect(const NoteDraft(title: ' A ', content: '  isi\n').toJson(), {
      'title': 'A',
      'content': '  isi\n',
      'course_id': null,
      'attachments': <Object?>[],
    });
  });
}
