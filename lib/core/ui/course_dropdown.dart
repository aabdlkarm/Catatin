import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/courses/ui/courses_controller.dart';
import 'theme/catatin_colors.dart';
import '../l10n/strings.dart';

class CourseDropdown extends ConsumerWidget {
  const CourseDropdown({super.key, this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  static const _addNewSentinel = '__add_new_course__';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final courses = ref.watch(coursesControllerProvider).value ?? const [];
    // Nilai yang sudah tidak ada (matkul terhapus) diperlakukan sebagai kosong.
    final current = courses.any((c) => c.id == value) ? value : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              s.course,
              style: text.labelLarge?.copyWith(color: cc.textPrimary, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => context.push('/courses'),
              child: Text(
                s.manageCourses,
                style: text.labelSmall?.copyWith(color: cc.primary, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String?>(
          key: ValueKey('${current}_${courses.length}'),
          initialValue: current,
          dropdownColor: cc.card,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: cc.textSecondary),
          hint: Text(s.chooseCourse, style: text.bodyMedium?.copyWith(color: cc.textSecondary)),
          decoration: InputDecoration(
            filled: true,
            fillColor: cc.card,
            hintText: s.chooseCourse,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: cc.border, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: cc.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: cc.red, width: 1.5),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: cc.red, width: 1.5),
            ),
          ),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(s.chooseCourse, style: TextStyle(color: cc.textSecondary)),
            ),
            for (final c in courses) DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
            DropdownMenuItem<String?>(
              value: _addNewSentinel,
              child: Row(
                children: [
                  Icon(Icons.add_circle_outline_rounded, size: 18, color: cc.primary),
                  const SizedBox(width: 8),
                  Text(
                    s.addNewCourse,
                    style: TextStyle(color: cc.primary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
          onChanged: (selected) async {
            if (selected == _addNewSentinel) {
              final beforeIds = {for (final c in courses) c.id};
              await context.push('/courses/new');
              final updated = ref.read(coursesControllerProvider).value ?? const [];
              final newlyAdded = updated.where((c) => !beforeIds.contains(c.id)).firstOrNull;
              onChanged(newlyAdded?.id ?? current);
              return;
            }
            onChanged(selected);
          },
        ),
      ],
    );
  }
}