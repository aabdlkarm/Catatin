import 'dart:convert';
import 'dart:typed_data';

import '../../../core/storage/schema.dart';
import '../../courses/domain/course.dart';
import '../../flashcards/domain/flashcard.dart';
import '../../notes/domain/note.dart';
import '../../progress/domain/study_session.dart';
import '../../settings/domain/app_settings.dart';
import '../../tasks/domain/task.dart';

/// Penanda file cadangan Catatin dan versi formatnya.
///
/// Versi file cadangan sama dengan versi skema data ([schemaVersion]):
/// cadangan lama dimigrasikan dulu sebelum divalidasi.
const backupFormat = 'catatin-backup';
const backupVersion = schemaVersion;

/// Koleksi LocalStore yang ikut dicadangkan.
const backupCollections = ['tasks', 'courses', 'flashcards', 'notes', 'study_sessions'];

enum BackupError { invalid, tooNew }

class BackupException implements Exception {
  const BackupException(this.error, [this.detail]);

  final BackupError error;
  final String? detail;

  @override
  String toString() => 'BackupException($error${detail == null ? '' : ': $detail'})';
}

/// Isi satu file cadangan.
class BackupData {
  const BackupData({
    required this.collections,
    required this.profileName,
    this.avatar,
    this.settings,
    this.exportedAt,
  });

  /// Nama koleksi → baris JSON mentah (format sama dengan file LocalStore).
  final Map<String, List<Map<String, dynamic>>> collections;
  final String? profileName;

  /// Foto profil (JPEG), disimpan sebagai base64 di file.
  final Uint8List? avatar;
  final AppSettings? settings;
  final DateTime? exportedAt;

  List<Map<String, dynamic>> rows(String name) => collections[name] ?? const [];

  Map<String, dynamic> toJson() => {
    'format': backupFormat,
    'version': backupVersion,
    'exported_at': (exportedAt ?? DateTime.now()).toUtc().toIso8601String(),
    'data': {for (final c in backupCollections) c: rows(c)},
    'profile': {'full_name': profileName, if (avatar != null) 'avatar_base64': base64Encode(avatar!)},
    if (settings != null) 'settings': settings!.toJson(),
  };

  Uint8List encode() => Uint8List.fromList(utf8.encode(const JsonEncoder.withIndent('  ').convert(toJson())));

  /// Urai dan validasi isi file. Setiap baris diuji lewat model aplikasi
  /// sehingga data rusak ditolak sebelum menimpa apa pun.
  static BackupData decode(Uint8List bytes) {
    final Object? root;
    try {
      root = jsonDecode(utf8.decode(bytes));
    } on FormatException catch (e) {
      throw BackupException(BackupError.invalid, e.message);
    }
    if (root is! Map || root['format'] != backupFormat) throw const BackupException(BackupError.invalid, 'format');
    final version = root['version'];
    if (version is! int || version < 1) throw const BackupException(BackupError.invalid, 'version');
    if (version > backupVersion) throw const BackupException(BackupError.tooNew);
    final data = root['data'];
    if (data is! Map) throw const BackupException(BackupError.invalid, 'data');

    final parsers = <String, Object Function(Map<String, dynamic>)>{
      'tasks': Task.fromJson,
      'courses': Course.fromJson,
      'flashcards': Flashcard.fromJson,
      'notes': Note.fromJson,
      'study_sessions': StudySession.fromJson,
    };
    final raw = <String, List<Map<String, dynamic>>>{};
    for (final name in backupCollections) {
      final list = data[name] ?? const [];
      if (list is! List) throw BackupException(BackupError.invalid, name);
      raw[name] = [
        for (final r in list)
          if (r is Map) Map<String, dynamic>.from(r) else throw BackupException(BackupError.invalid, name),
      ];
    }
    // Cadangan versi lama dibawa ke bentuk data saat ini sebelum divalidasi.
    final collections = migrateCollections(raw, version);
    for (final name in backupCollections) {
      final ids = <String>{};
      for (final row in collections[name]!) {
        try {
          parsers[name]!(row);
        } on Object {
          throw BackupException(BackupError.invalid, '$name row');
        }
        if (!ids.add(row['id'] as String)) throw BackupException(BackupError.invalid, '$name duplicate id');
      }
    }

    final profile = root['profile'];
    String? name;
    Uint8List? avatar;
    if (profile is Map) {
      final n = profile['full_name'];
      if (n is String && n.trim().isNotEmpty) name = n.trim();
      final a = profile['avatar_base64'];
      if (a is String && a.isNotEmpty) {
        try {
          avatar = base64Decode(a);
        } on FormatException {
          throw const BackupException(BackupError.invalid, 'avatar');
        }
      }
    }
    final settings = root['settings'];
    final exported = root['exported_at'];
    return BackupData(
      collections: collections,
      profileName: name,
      avatar: avatar,
      settings: settings is Map ? AppSettings.fromJson(Map<String, dynamic>.from(settings)) : null,
      exportedAt: exported is String ? DateTime.tryParse(exported)?.toLocal() : null,
    );
  }
}
