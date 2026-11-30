import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Penyimpanan lokal: satu file JSON per koleksi di [dir].
///
/// Setiap koleksi diproses berurutan (baca-ubah-tulis tidak saling menimpa)
/// dan ditulis atomik lewat file sementara + rename, jadi file tidak pernah
/// setengah tertulis bila aplikasi mati di tengah penyimpanan.
class LocalStore {
  LocalStore(this.dir);

  final Directory dir;
  final _queues = <String, Future<void>>{};

  /// Folder untuk berkas biner (mis. foto profil).
  Directory get filesDir => Directory('${dir.path}/files');

  File _file(String name) => File('${dir.path}/$name.json');

  Future<T> _serial<T>(String name, Future<T> Function() body) {
    final result = (_queues[name] ?? Future<void>.value()).then((_) => body());
    _queues[name] = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  Future<Object?> _read(String name) async {
    final f = _file(name);
    if (!await f.exists()) return null;
    return jsonDecode(await f.readAsString());
  }

  Future<void> _write(String name, Object value) async {
    await dir.create(recursive: true);
    final tmp = File('${dir.path}/$name.json.tmp');
    await tmp.writeAsString(jsonEncode(value), flush: true);
    await tmp.rename(_file(name).path);
  }

  static List<Map<String, dynamic>> _asList(Object? raw) =>
      raw == null ? [] : [for (final e in raw as List) Map<String, dynamic>.from(e as Map)];

  Future<List<Map<String, dynamic>>> readList(String name) => _serial(name, () async => _asList(await _read(name)));

  Future<void> writeList(String name, List<Map<String, dynamic>> rows) => _serial(name, () => _write(name, rows));

  /// Baca-ubah-tulis koleksi secara atomik terhadap operasi lain di koleksi yang sama.
  Future<void> updateList(String name, List<Map<String, dynamic>> Function(List<Map<String, dynamic>> rows) change) =>
      _serial(name, () async => _write(name, change(_asList(await _read(name)))));

  Future<Map<String, dynamic>?> readMap(String name) => _serial(name, () async {
    final raw = await _read(name);
    return raw == null ? null : Map<String, dynamic>.from(raw as Map);
  });

  Future<void> writeMap(String name, Map<String, dynamic> value) => _serial(name, () => _write(name, value));
}

final _random = Random.secure();
var _counter = 0;

/// ID unik lokal (pengganti UUID dari database).
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
    '${(_counter++ & 0xFFFF).toRadixString(36)}'
    '${_random.nextInt(1 << 32).toRadixString(36)}';

/// Di-override di `main` dengan folder dokumen aplikasi.
final localStoreProvider = Provider<LocalStore>(
  (_) => throw UnimplementedError('localStoreProvider harus di-override'),
);
