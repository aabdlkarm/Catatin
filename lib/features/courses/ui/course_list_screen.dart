import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/app_fab.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../domain/course.dart';
import 'courses_controller.dart';

String courseSchedule(Course c) => [
  '${dayNames[c.dayOfWeek - 1]} · ${formatMinute(c.startMinute)}–${formatMinute(c.endMinute)}',
  if (c.room != null) c.room!,
].join(' · ');

class CourseListScreen extends ConsumerWidget {
  const CourseListScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Course c) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus mata kuliah?',
      body: 'Tugas, flashcard, dan catatan terkait tidak ikut terhapus.',
      confirmLabel: 'Hapus',
    );
    if (!ok) return;
    try {
      await ref.read(coursesControllerProvider.notifier).remove(c.id);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghapus. Coba lagi.')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesControllerProvider);
    return Scaffold(
      appBar: AppTopBar.back('Mata Kuliah'),
      // Rute layar penuh (di luar shell): tidak ada nav bawah.
      floatingActionButton: AppFab(
        tooltip: 'Tambah mata kuliah',
        aboveNav: false,
        onPressed: () => context.push('/calendar/courses/new'),
      ),
      body: courses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(coursesControllerProvider)),
        data: (list) => list.isEmpty
            ? const EmptyState(icon: Icons.school_rounded, message: 'Belum ada mata kuliah.')
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                children: [
                  for (final c in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _CourseRow(
                        course: c,
                        onEdit: () => context.push('/calendar/courses/${c.id}'),
                        onDelete: () => _delete(context, ref, c),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Kartu matkul (UI-CAL-4): titik warna 14, nama, jadwal, ubah & hapus.
class _CourseRow extends StatelessWidget {
  const _CourseRow({required this.course, required this.onEdit, required this.onDelete});

  final Course course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
      onTap: onEdit,
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Color(course.color)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(course.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.labelLarge),
                const SizedBox(height: 2),
                Text(courseSchedule(course), maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Ubah',
            icon: Icon(Icons.edit_outlined, color: cc.textSecondary),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: Icon(Icons.delete_outline_rounded, color: cc.red),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
