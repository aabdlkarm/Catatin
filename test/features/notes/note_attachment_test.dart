import 'dart:io';

import 'package:catatin_app/core/storage/local_store.dart';
import 'package:catatin_app/features/notes/data/attachment_store.dart';
import 'package:catatin_app/features/notes/data/local_note_repository.dart';
import 'package:catatin_app/features/notes/domain/note.dart';
import 'package:catatin_app/features/notes/domain/note_attachment.dart';
import 'package:flutter_test/flutter_test.dart';

NoteAttachment att(String name, {String id = 'x1', int size = 10}) =>
    NoteAttachment(id: id, name: name, storedName: '$id.${name.split('.').last}', sizeBytes: size);

Stream<List<int>> bytesOf(int n, {int chunk = 1024}) async* {
  var left = n;
  while (left > 0) {
    final c = left < chunk ? left : chunk;
    yield List<int>.filled(c, 7);
    left -= c;
  }
}

void main() {
  group('NoteAttachment', () {
    test('jenis berkas dari ekstensi (tanpa peduli huruf besar)', () {
      expect(att('foto.JPG').kind, AttachmentKind.image);
      expect(att('foto.JPG').isImage, isTrue);
      expect(att('laporan.pdf').kind, AttachmentKind.pdf);
      expect(att('tugas.docx').kind, AttachmentKind.word);
      expect(att('slide.pptx').kind, AttachmentKind.slides);
      expect(att('nilai.xlsx').kind, AttachmentKind.sheet);
      expect(att('data.csv').kind, AttachmentKind.sheet);
      expect(att('arsip.zip').kind, AttachmentKind.other);
      expect(att('tanpaekstensi').extension, isEmpty);
    });

    test('JSON bolak-balik', () {
      final a = att('laporan.pdf', size: 1234);
      expect(NoteAttachment.fromJson(a.toJson()), a);
    });

    test('data lama tanpa kolom lampiran = daftar kosong; baris rusak dilewati', () {
      expect(NoteAttachment.listFromJson(null), isEmpty);
      final list = NoteAttachment.listFromJson([
        {'id': 'a', 'name': 'a.pdf', 'file': 'a.pdf', 'size': 5},
        {'id': 'rusak'},
        'bukan map',
      ]);
      expect(list.map((e) => e.id), ['a']);
    });

    test('Note.fromJson membaca lampiran; NoteDraft.toJson menuliskannya', () {
      final a = att('a.pdf');
      final n = Note.fromJson({
        'id': 'n1',
        'title': 'T',
        'content': '',
        'updated_at': '2026-11-23T05:00:00Z',
        'attachments': [a.toJson()],
      });
      expect(n.attachments, [a]);
      expect(NoteDraft(title: 'T', content: '', attachments: [a]).toJson()['attachments'], [a.toJson()]);
    });
  });

  group('AttachmentStore & repository', () {
    late Directory dir;
    late LocalStore store;
    late AttachmentStore files;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('catatin_att_');
      store = LocalStore(dir);
      files = AttachmentStore(store);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('add menyalin isi, mencatat ukuran, dan menjaga ekstensi', () async {
      final a = await files.add(name: 'Laporan Akhir.PDF', bytes: bytesOf(3000));
      expect(a.name, 'Laporan Akhir.PDF');
      expect(a.sizeBytes, 3000);
      expect(a.storedName, endsWith('.pdf'));
      expect(files.fileOf(a).lengthSync(), 3000);
    });

    test('path pada nama dibuang; ekstensi aneh tidak dipakai', () async {
      final a = await files.add(name: '../../etc/pass wd.p/d f', bytes: bytesOf(5));
      expect(a.name, 'pass wd.p/d f'.split('/').last);
      expect(a.storedName.contains('/'), isFalse);
      expect(a.storedName.contains('..'), isFalse);
    });

    test('berkas melebihi batas ditolak dan tidak meninggalkan sisa', () async {
      await expectLater(
        files.add(
          name: 'besar.bin',
          bytes: bytesOf(maxAttachmentBytes + 1, chunk: 1024 * 1024),
        ),
        throwsA(isA<AttachmentTooLarge>()),
      );
      expect(files.dir.listSync(), isEmpty);
    });

    test('deleteStored menolak nama berisi path', () async {
      final outside = File('${dir.path}/rahasia.txt')..writeAsStringSync('x');
      await files.deleteStored('../rahasia.txt');
      expect(outside.existsSync(), isTrue);
    });

    test('edit catatan menghapus berkas lampiran yang dibuang; hapus catatan menghapus semuanya', () async {
      final repo = LocalNoteRepository(store);
      final a = await files.add(name: 'a.pdf', bytes: bytesOf(10));
      final b = await files.add(name: 'b.png', bytes: bytesOf(10));
      await repo.add(NoteDraft(title: 'N', content: '', attachments: [a, b]));
      final id = (await repo.fetchAll()).single.id;
      expect((await repo.fetchAll()).single.attachments.length, 2);

      await repo.update(id, NoteDraft(title: 'N', content: '', attachments: [a]));
      expect(files.fileOf(a).existsSync(), isTrue);
      expect(files.fileOf(b).existsSync(), isFalse);
      expect((await repo.fetchAll()).single.attachments, [a]);

      await repo.delete(id);
      expect(files.fileOf(a).existsSync(), isFalse);
      expect(await repo.fetchAll(), isEmpty);
    });
  });
}
