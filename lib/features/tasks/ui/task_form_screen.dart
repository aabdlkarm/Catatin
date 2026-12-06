import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/ui/course_dropdown.dart';
import '../../../core/ui/form_scaffold.dart';
import '../../../core/ui/pickers.dart';
import '../../../core/validation.dart';
import '../../courses/ui/courses_controller.dart';
import '../domain/task.dart';
import 'tasks_controller.dart';
import '../../../core/l10n/strings.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({super.key});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  DateTime? _due;
  String? _courseId;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(tasksControllerProvider.notifier)
          .add(
            TaskDraft(
              title: _title.text.trim(),
              description: nullIfBlank(_desc.text),
              dueAt: _due,
              courseId: sanitizeCourseId(ref.read(coursesControllerProvider), _courseId),
            ),
          );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.s.saveFailed)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return FormScaffold(
      title: s.newTask,
      submitLabel: s.save,
      onSubmit: _save,
      saving: _saving,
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
