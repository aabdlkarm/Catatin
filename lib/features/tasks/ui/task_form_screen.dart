import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/course_dropdown.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/form_scaffold.dart';
import '../../../core/ui/pickers.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../../core/validation.dart';
import '../../courses/ui/courses_controller.dart';
import '../domain/task.dart';
import 'tasks_controller.dart';

/// Form tambah tugas, atau ubah tugas bila [taskId] diisi.
class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({super.key, this.taskId});

  /// null = tugas baru.
  final String? taskId;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  DateTime? _due;
  String? _courseId;
  Task? _original;
  bool _saving = false;

  bool get _isEdit => widget.taskId != null;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  /// Isi form sekali dari data tugas yang diubah.
  void _fill(Task t) {
    if (_original != null) return;
    _original = t;
    _title.text = t.title;
    _desc.text = t.description ?? '';
    _due = t.dueAt;
    _courseId = t.courseId;
  }

  Future<void> _pickDue() async {
    final base = _due ?? ref.read(clockProvider)();
    final date = await ref.read(datePickerProvider)(context, base);
    if (date == null || !mounted) return;
    final time = await ref.read(timePickerProvider)(
      context,
      _due == null ? const TimeOfDay(hour: 23, minute: 59) : TimeOfDay.fromDateTime(_due!),
    );
    final t = time ?? const TimeOfDay(hour: 23, minute: 59);
    setState(() => _due = DateTime(date.year, date.month, date.day, t.hour, t.minute));
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final draft = TaskDraft(
      title: _title.text.trim(),
      description: nullIfBlank(_desc.text),
      dueAt: _due,
      courseId: sanitizeCourseId(ref.read(coursesControllerProvider), _courseId),
    );
    try {
      final ctrl = ref.read(tasksControllerProvider.notifier);
      if (_isEdit) {
        await ctrl.edit(widget.taskId!, draft);
      } else {
        await ctrl.add(draft);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) _snack(context.s.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final t = _original;
    if (t == null || _saving) return;
    final ok = await showConfirmDialog(
      context,
      title: context.s.deleteTaskTitle,
      body: context.s.deleteTaskBody(t.title),
      confirmLabel: context.s.delete,
    );
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(tasksControllerProvider.notifier).remove(t);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) _snack(context.s.deleteFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    if (_isEdit && _original == null) {
      final tasks = ref.watch(tasksControllerProvider);
      final found = tasks.value?.where((t) => t.id == widget.taskId).firstOrNull;
      if (found == null) {
        return Scaffold(
          appBar: AppTopBar.back(s.editTask),
          body: tasks.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(tasksControllerProvider)),
            data: (_) => Center(
              child: Padding(padding: const EdgeInsets.all(24), child: Text(s.taskNotFound, textAlign: TextAlign.center)),
            ),
          ),
        );
      }
      _fill(found);
    }
    return FormScaffold(
      title: _isEdit ? s.editTask : s.newTask,
      submitLabel: s.save,
      onSubmit: _save,
      saving: _saving,
      actions: [
        if (_isEdit)
          TopBarAction(icon: Icons.delete_outline_rounded, tooltip: s.delete, color: context.cc.red, onPressed: _delete),
      ],
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _title,
              decoration: InputDecoration(labelText: s.titleField),
              validator: (v) => requiredText(v, max: 200),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _desc,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(labelText: s.description, hintText: s.optional, alignLabelWithHint: true),
              validator: (v) => optionalText(v, max: 2000),
            ),
            const SizedBox(height: 18),
            InkWell(
              onTap: _pickDue,
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: InputDecoration(labelText: s.deadline, suffixIcon: const Icon(Icons.schedule_rounded)),
                child: Text(_due == null ? s.pickDeadline : formatDue(_due!)),
              ),
            ),
            if (_due != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(onPressed: () => setState(() => _due = null), child: Text(s.clearDeadline)),
              ),
            const SizedBox(height: 18),
            CourseDropdown(value: _courseId, onChanged: (v) => setState(() => _courseId = v)),
          ],
        ),
      ),
    );
  }
}
