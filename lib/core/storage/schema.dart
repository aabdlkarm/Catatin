import 'local_store.dart';

/// Versi skema data saat ini. Naikkan setiap kali bentuk baris koleksi berubah,
/// lalu tambahkan migrasinya di [_migrations].
///
/// Riwayat:
/// - 1: versi awal (tanpa penanda versi).
/// - 2: flashcard mendapat kolom jadwal pengulangan berjarak.
const schemaVersion = 2;

/// Nama koleksi LocalStore yang menyimpan versi skema perangkat.
const metaCollection = 'meta';

typedef Rows = List<Map<String, dynamic>>;

/// Migrasi ke versi `key` dari versi sebelumnya: nama koleksi → pengubah baris.
///
/// Aturan migrasi:
/// - Harus idempoten (aman dijalankan ulang), karena aplikasi bisa mati di
///   tengah migrasi sebelum versi baru tersimpan.
/// - Jangan memakai model aplikasi; tulis nilai apa adanya, agar migrasi lama
///   tetap benar walaupun model berubah di kemudian hari.
final Map<int, Map<String, Rows Function(Rows)>> _migrations = {
  2: {
    'flashcards': (rows) => [
      for (final r in rows)
        {
          'due_at': null,
          'interval_days': 0,
          'ease': 2.5,
          'reps': 0,
          'lapses': 0,
          'reviewed_at': null,
          ...r,
        },
    ],
  },
};

/// Koleksi yang disentuh migrasi dari versi [from] ke [schemaVersion].
Set<String> collectionsToMigrate(int from) => {
  for (var v = from + 1; v <= schemaVersion; v++) ...?_migrations[v]?.keys,
};

/// Migrasikan [data] (nama koleksi → baris) dari versi [from] ke [schemaVersion].
/// Dipakai untuk data di perangkat dan untuk file cadangan lama.
Map<String, Rows> migrateCollections(Map<String, Rows> data, int from) {
  final out = {...data};
  for (var v = from + 1; v <= schemaVersion; v++) {
    for (final MapEntry(key: name, value: change) in (_migrations[v] ?? const {}).entries) {
      final rows = out[name];
      if (rows != null) out[name] = change(rows);
    }
  }
  return out;
}

/// Versi skema data di perangkat. Tanpa penanda = versi 1 (sebelum ada penanda).
Future<int> storedSchemaVersion(LocalStore store) async {
  final v = (await store.readMap(metaCollection))?['schema_version'];
  return v is int && v >= 1 ? v : 1;
}

/// Bawa data di perangkat ke [schemaVersion]. Dipanggil sekali saat aplikasi mulai.
///
/// Koleksi ditulis lebih dulu, penanda versi paling akhir; bila aplikasi mati
/// di tengah jalan, migrasi diulang dan (karena idempoten) hasilnya sama.
/// Data dari versi aplikasi yang lebih baru dibiarkan apa adanya.
Future<void> migrateStore(LocalStore store) async {
  final from = await storedSchemaVersion(store);
  if (from >= schemaVersion) return;
  final names = collectionsToMigrate(from);
  final data = {for (final n in names) n: await store.readList(n)};
  final migrated = migrateCollections(data, from);
  for (final n in names) {
    // Koleksi kosong tidak perlu ditulis (mis. pemasangan baru).
    if (data[n]!.isNotEmpty) await store.writeList(n, migrated[n]!);
  }
  await store.writeMap(metaCollection, {'schema_version': schemaVersion});
}
