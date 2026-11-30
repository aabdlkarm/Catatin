import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/courses/ui/courses_controller.dart';

class CourseDropdown extends ConsumerWidget {
  const CourseDropdown({super.key, this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesControllerProvider).value ?? const [];
    // Nilai yang sudah tidak ada (matkul terhapus) diperlakukan sebagai kosong.
    final current = courses.any((c) => c.id == value) ? value : null;
    return DropdownButtonFormField<String?>(
      key: ValueKey(current),
      initialValue: current,
      decoration: const InputDecoration(labelText: 'Mata kuliah'),
      items: [
        const DropdownMenuItem<String?>(value: null, child: Text('Tanpa mata kuliah')),
        for (final c in courses) DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
      ],
      onChanged: onChanged,
    );
  }
}
