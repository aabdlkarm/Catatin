/// Batas ukuran satu lampiran (melindungi penyimpanan & memori).
const maxAttachmentBytes = 25 * 1024 * 1024;

/// Batas jumlah lampiran dalam satu catatan.
const maxAttachmentsPerNote = 10;

const _imageExtensions = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', 'heic', 'heif'};
const _wordExtensions = {'doc', 'docx', 'odt', 'rtf', 'txt'};
const _slideExtensions = {'ppt', 'pptx', 'odp', 'key'};
const _sheetExtensions = {'xls', 'xlsx', 'xlsm', 'csv', 'tsv', 'ods'};

enum AttachmentKind { image, pdf, word, slides, sheet, other }

/// Satu berkas yang dilampirkan ke catatan.
///
/// Berkasnya disalin ke folder aplikasi dan hanya nama simpannya
/// ([storedName]) yang dicatat, bukan path lengkap. Dengan begitu data tetap
/// valid bila folder aplikasi berpindah (mis. setelah pemulihan cadangan).
class NoteAttachment {
  const NoteAttachment({required this.id, required this.name, required this.storedName, required this.sizeBytes});

  final String id;

  /// Nama asli berkas, ditampilkan ke pengguna.
  final String name;

  /// Nama berkas di folder lampiran (`<id>.<ekstensi>`).
  final String storedName;
  final int sizeBytes;

  /// Ekstensi huruf kecil tanpa titik; kosong bila tidak ada.
  String get extension {
    final dot = name.lastIndexOf('.');
    return dot < 0 || dot == name.length - 1 ? '' : name.substring(dot + 1).toLowerCase();
  }

  AttachmentKind get kind {
    final e = extension;
    if (_imageExtensions.contains(e)) return AttachmentKind.image;
    if (e == 'pdf') return AttachmentKind.pdf;
    if (_wordExtensions.contains(e)) return AttachmentKind.word;
    if (_slideExtensions.contains(e)) return AttachmentKind.slides;
    if (_sheetExtensions.contains(e)) return AttachmentKind.sheet;
    return AttachmentKind.other;
  }

  bool get isImage => kind == AttachmentKind.image;

  factory NoteAttachment.fromJson(Map<String, dynamic> j) => NoteAttachment(
    id: j['id'] as String,
    name: j['name'] as String,
    storedName: j['file'] as String,
    sizeBytes: (j['size'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'file': storedName, 'size': sizeBytes};

  /// Urai daftar lampiran dari JSON. Baris yang rusak dilewati; data lama
  /// tanpa kolom ini menghasilkan daftar kosong.
  static List<NoteAttachment> listFromJson(Object? raw) {
    if (raw is! List) return const [];
    final out = <NoteAttachment>[];
    for (final e in raw) {
      if (e is! Map) continue;
      try {
        out.add(NoteAttachment.fromJson(Map<String, dynamic>.from(e)));
      } on Object {
        // Lewati baris rusak.
      }
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is NoteAttachment &&
      other.id == id &&
      other.name == name &&
      other.storedName == storedName &&
      other.sizeBytes == sizeBytes;

  @override
  int get hashCode => Object.hash(id, name, storedName, sizeBytes);
}
