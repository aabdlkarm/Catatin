import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_card.dart';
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
  final _subtaskCtrl = TextEditingController();
  DateTime? _due;
  String? _courseId;
  bool _isExam = false;
  List<Subtask> _subtasks = [];
  Task? _original;
  bool _saving = false;

  bool get _isEdit => widget.taskId != null;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _subtaskCtrl.dispose();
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
    _isExam = t.isExam;
    _subtasks = [...t.subtasks];
  }

  void _addSubtask() {
    final text = _subtaskCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _subtasks.add(Subtask(title: text));
      _subtaskCtrl.clear();
    });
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
    final pendingSubtask = _subtaskCtrl.text.trim();
    final finalSubtasks = [
      ..._subtasks,
      if (pendingSubtask.isNotEmpty) Subtask(title: pendingSubtask),
    ];
    setState(() => _saving = true);
    final draft = TaskDraft(
      title: _title.text.trim(),
      description: nullIfBlank(_desc.text),
      dueAt: _due,
      courseId: sanitizeCourseId(ref.read(coursesControllerProvider), _courseId),
      isExam: _isExam,
      subtasks: finalSubtasks,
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
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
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
          TopBarAction(icon: Icons.delete_outline_rounded, tooltip: s.delete, color: cc.red, onPressed: _delete),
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
            const SizedBox(height: 18),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(Icons.quiz_rounded, color: _isExam ? cc.yellow : cc.textSecondary),
                title: Text(s.examTag, style: text.labelLarge),
                subtitle: Text(s.examTagHint, style: text.bodySmall),
                value: _isExam,
                activeTrackColor: cc.primary,
                onChanged: (v) => setState(() => _isExam = v),
              ),
            ),
            const SizedBox(height: 18),
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.checklist_rounded, size: 18, color: cc.primaryStrong),
                      const SizedBox(width: 8),
                      Expanded(child: Text(s.subtasks, style: text.labelLarge)),
                      if (_subtasks.isNotEmpty)
                        Text(
                          s.subtaskProgress(_subtasks.where((e) => e.isDone).length, _subtasks.length),
                          style: text.bodySmall,
                        ),
                    ],
                  ),
                  if (_subtasks.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    for (var i = 0; i < _subtasks.length; i++)
                      Row(
                        children: [
                          Checkbox(
                            value: _subtasks[i].isDone,
                            activeColor: cc.primary,
                            visualDensity: VisualDensity.compact,
                            onChanged: (v) => setState(() {
                              _subtasks[i] = _subtasks[i].copyWith(isDone: v ?? false);
                            }),
                          ),
                          Expanded(
                            child: Text(
                              _subtasks[i].title,
                              style: text.bodyMedium!.copyWith(
                                decoration: _subtasks[i].isDone ? TextDecoration.lineThrough : null,
                                color: _subtasks[i].isDone ? cc.textSecondary : cc.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: s.delete,
                            icon: Icon(Icons.close_rounded, size: 18, color: cc.textSecondary),
                            onPressed: () => setState(() => _subtasks.removeAt(i)),
                          ),
                        ],
                      ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _subtaskCtrl,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _addSubtask(),
                          decoration: InputDecoration(
                            hintText: s.addSubtaskHint,
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: s.addSubtask,
                        onPressed: _addSubtask,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}