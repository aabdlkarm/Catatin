import 'package:catatin_app/core/ui/pickers.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';

/// Picker waktu/tanggal yang mengembalikan nilai antrean secara berurutan.
List<Override> fakePickers({List<TimeOfDay?> times = const [], List<DateTime?> dates = const []}) {
  final t = [...times];
  final d = [...dates];
  return [
    timePickerProvider.overrideWithValue((context, initial) async => t.isEmpty ? null : t.removeAt(0)),
    datePickerProvider.overrideWithValue((context, initial) async => d.isEmpty ? null : d.removeAt(0)),
  ];
}
