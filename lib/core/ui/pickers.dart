import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef TimePicker = Future<TimeOfDay?> Function(BuildContext context, TimeOfDay initial);
typedef DatePicker = Future<DateTime?> Function(BuildContext context, DateTime initial);

/// Dibungkus provider agar test bisa mengganti dialog dengan nilai tetap.
final timePickerProvider = Provider<TimePicker>(
  (_) =>
      (context, initial) => showTimePicker(
        context: context,
        initialTime: initial,
        builder: (context, child) =>
            MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
      ),
);

final datePickerProvider = Provider<DatePicker>(
  (_) =>
      (context, initial) =>
          showDatePicker(context: context, initialDate: initial, firstDate: DateTime(2000), lastDate: DateTime(2100)),
);
