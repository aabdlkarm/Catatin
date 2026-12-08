import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../domain/note_attachment.dart';

/// Berkas melebihi [maxAttachmentBytes].
class AttachmentTooLarge implements Exception {
  const AttachmentTooLarge(this.name);

  final String name;

  @override
  String toString() => 'AttachmentTooLarge($name)';
}

/// Menyimpan berkas lampiran di `<LocalStore>/files/attachments`.
class AttachmentStore {
  AttachmentStore(this._store);

  final LocalStore _store;

  Directory get dir => Directory('${_store.filesDir.path}/attachments');

  File fileOf(NoteAttachment a) => File('${dir.path}/${a.storedName}');

  /// Salin [bytes] ke folder lampiran. Dibaca bertahap (tidak dimuat penuh ke
  /// memori) dan dihentikan bila melewati [maxAttachmentBytes]; berkas yang
  /// setengah tertulis dihapus.
  Future<NoteAttachment> add({required String name, required Stream<List<int>> bytes}) async {
    final cleanName = _cleanName(name);
    final id = newId();
    final stored = '$id${_safeExtension(cleanName)}';
    await dir.create(recursive: true);
    final file = File('${dir.path}/$stored');
    final sink = file.openWrite();
    var size = 0;
    try {
      await for (final chunk in bytes) {
        size += chunk.length;
        if (size > maxAttachmentBytes) throw AttachmentTooLarge(cleanName);
        sink.add(chunk);
      }
      await sink.flush();
      await sink.close();
    } on Object {
      try {
        await sink.close();
      } on Object {
        // Abaikan: yang penting berkas sisa dibersihkan.
      }
      if (await file.exists()) await file.delete();
      rethrow;
    }
    return NoteAttachment(id: id, name: cleanName, storedName: stored, sizeBytes: size);
  }

  /// Hapus berkas lampiran dari penyimpanan; diam bila sudah tidak ada.
  Future<void> delete(NoteAttachment a) => deleteStored(a.storedName);

  Future<void> deleteStored(String storedName) async {
    // Nama simpan dibuat aplikasi sendiri; tolak yang berisi path agar data
    // cadangan yang diubah tangan tidak bisa menghapus berkas lain.
    if (storedName.isEmpty || storedName.contains('/') || storedName.contains(r'\') || storedName.contains('..')) {
      return;
    }
    try {
      final f = File('${dir.path}/$storedName');
      if (await f.exists()) await f.delete();
    } on FileSystemException {
      // Sudah tidak ada / tidak bisa dihapus: tidak apa-apa.
    }
  }

  Future<void> deleteAll(Iterable<NoteAttachment> items) async {
    for (final a in items) {
      await delete(a);
    }
  }

  static String _cleanName(String name) {
    final base = name.split('/').last.split(r'\').last.trim();
    return base.isEmpty ? 'file' : base;
  }

  static String _safeExtension(String name) {
    final dot = name.lastIndexOf('.');
    if (dot < 0) return '';
    final ext = name.substring(dot + 1);
    return RegExp(r'^[A-Za-z0-9]{1,10}$').hasMatch(ext) ? '.${ext.toLowerCase()}' : '';
  }
}

final attachmentStoreProvider = Provider<AttachmentStore>((ref) => AttachmentStore(ref.watch(localStoreProvider)));
