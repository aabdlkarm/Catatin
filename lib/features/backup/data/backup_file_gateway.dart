import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Batas ukuran file cadangan yang mau dibaca (melindungi memori).
const maxBackupBytes = 25 * 1024 * 1024;

/// Dialog simpan/pilih file sistem. Dibungkus agar bisa diganti di test.
abstract class BackupFileGateway {
  /// true bila tersimpan, false bila dibatalkan.
  Future<bool> save(String fileName, Uint8List bytes);

  /// Isi file yang dipilih, null bila dibatalkan.
  Future<Uint8List?> pick();
}

class SystemBackupFileGateway implements BackupFileGateway {
  const SystemBackupFileGateway();

  @override
  Future<bool> save(String fileName, Uint8List bytes) async =>
      await FilePicker.saveFile(fileName: fileName, bytes: bytes, mimeType: 'application/json') != null;

  @override
  Future<Uint8List?> pick() async {
    final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['json']);
    if (files.isEmpty) return null;
    final f = files.first;
    final size = await f.length();
    if (size != null && size > maxBackupBytes) throw const FormatException('file terlalu besar');
    return f.readAsBytes();
  }
}

final backupFileGatewayProvider = Provider<BackupFileGateway>((_) => const SystemBackupFileGateway());
