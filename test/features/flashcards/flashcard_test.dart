import 'package:catatin_app/features/flashcards/domain/flashcard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson', () {
    final f = Flashcard.fromJson({
      'id': 'f1',
      'front': 'Q',
      'back': 'A',
      'course_id': 'c1',
      'created_at': '2026-11-23T00:00:00Z',
    });
    expect(f.front, 'Q');
    expect(f.back, 'A');
    expect(f.courseId, 'c1');
    expect(f.createdAt, DateTime.utc(2026, 11, 23).toLocal());
  });

  test('toJson trim depan/belakang', () {
    expect(const FlashcardDraft(front: ' Q ', back: ' A\n').toJson(), {'front': 'Q', 'back': 'A', 'course_id': null});
  });
}
