import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('layar fitur tidak memakai hex warna lepas', () {
    final offenders = Directory('lib/features')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) {
          final path = f.path.replaceAll(r'\', '/');
          return path.contains('/ui/') && path.endsWith('.dart');
        })
        .where((f) => RegExp(r'Color\(0x|\bColors\.(?!transparent)').hasMatch(f.readAsStringSync()))
        .map((f) => f.path.replaceAll(r'\', '/'))
        .toList();
    expect(offenders, isEmpty);
  });

  test('widget bersama juga hanya memakai token', () {
    final offenders = Directory('lib/core/ui')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) {
          final path = f.path.replaceAll(r'\', '/');
          return path.endsWith('.dart') && !path.contains('/theme/');
        })
        .where((f) => RegExp(r'Color\(0x|\bColors\.(?!transparent)').hasMatch(f.readAsStringSync()))
        .map((f) => f.path.replaceAll(r'\', '/'))
        .toList();
    expect(offenders, isEmpty);
  });
}