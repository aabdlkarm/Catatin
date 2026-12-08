import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';

/// Berkas yang dipilih pengguna, belum disalin ke penyimpanan aplikasi.
class PickedAttachment {
  const PickedAttachment({required this.name, required this.open});

  final String name;

  /// Membuka aliran isi berkas (dibaca bertahap saat disalin).
  final Stream<List<int>> Function() open;
}

/// Dialog pilih foto/berkas sistem. Dibungkus agar bisa diganti di test.
abstract class AttachmentPicker {
  /// Foto dari galeri (boleh banyak); kosong bila dibatalkan.
  Future<List<PickedAttachment>> pickPhotos();

  /// Foto dari kamera; null bila dibatalkan.
  Future<PickedAttachment?> takePhoto();

  /// Berkas apa pun (PDF, Word, PPT, Excel, CSV, ...); kosong bila dibatalkan.
  Future<List<PickedAttachment>> pickFiles();
}

class SystemAttachmentPicker implements AttachmentPicker {
  const SystemAttachmentPicker();

  // Foto diperkecil (maks 2048 px) supaya lampiran tidak membengkak.
  static const _maxSide = 2048.0;
  static const _quality = 85;

  PickedAttachment _fromXFile(XFile f) => PickedAttachment(name: f.name, open: () => f.openRead());

  @override
  Future<List<PickedAttachment>> pickPhotos() async {
    final files = await ImagePicker().pickMultiImage(maxWidth: _maxSide, maxHeight: _maxSide, imageQuality: _quality);
    return [for (final f in files) _fromXFile(f)];
  }

  @override
  Future<PickedAttachment?> takePhoto() async {
    final f = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
    );
    return f == null ? null : _fromXFile(f);
  }

  @override
  Future<List<PickedAttachment>> pickFiles() async {
    final files = await FilePicker.pickFiles();
    return [for (final f in files) PickedAttachment(name: f.name, open: () => f.readAsByteStream())];
  }
}

final attachmentPickerProvider = Provider<AttachmentPicker>((_) => const SystemAttachmentPicker());

/// Membuka berkas dengan aplikasi lain di perangkat. true bila berhasil dibuka.
final attachmentOpenerProvider = Provider<Future<bool> Function(String path)>(
  (_) =>
      (path) async => (await OpenFilex.open(path)).type == ResultType.done,
);
