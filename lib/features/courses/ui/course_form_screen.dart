import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/form_scaffold.dart';
import '../../../core/ui/pickers.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/validation.dart';
import '../domain/course.dart';
import '../domain/course_conflicts.dart';
import 'courses_controller.dart';
import '../../../core/l10n/strings.dart';

class CourseFormScreen extends ConsumerStatefulWidget {
  const CourseFormScreen({super.key, this.courseId});

  /// null = tambah baru.
  final String? courseId;

  @override
  ConsumerState<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends ConsumerState<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _lecturer = TextEditingController();
  final _room = TextEditingController();
  final _maxAbsences = TextEditingController();
  int _day = 1;
  int _start = 8 * 60;
  int _end = 9 * 60 + 40;
  int _color = courseColors.first;
  int _absentCount = 0;

  /// Warna tersimpan dari luar palet (mis. palet v1); tetap bisa dipilih.
  int? _legacyColor;
  bool _saving = false;
  bool _loaded = false;
  String? _timeError;

  bool get _isEdit => widget.courseId != null;

  void _fill(List<Course> courses) {
    if (_loaded || !_isEdit) return;
    final c = courses.where((c) => c.id == widget.courseId).firstOrNull;
    if (c == null) return;
    _loaded = true;
    _name.text = c.name;
    _lecturer.text = c.lecturer ?? '';
    _room.text = c.room ?? '';
    _day = c.dayOfWeek;
    _start = c.startMinute;
    _end = c.endMinute;
    _color = c.color;
    _absentCount = c.absentCount;
    _maxAbsences.text = c.maxAbsences?.toString() ?? '';
    if (!courseColors.contains(c.color)) _legacyColor = c.color;
  }

  @override
  void dispose() {
    _name.dispose();
    _lecturer.dispose();
    _room.dispose();
    _maxAbsences.dispose();
    super.dispose();
  }

  Future<void> _pickTime(bool start) async {
    final current = start ? _start : _end;
    final t = await ref.read(timePickerProvider)(context, TimeOfDay(hour: current ~/ 60, minute: current % 60));
    if (t == null) return;
    setState(() {
      final m = t.hour * 60 + t.minute;
      if (start) {
        _start = m;
      } else {
        _end = m;
      }
      _timeError = null;
    });
  }

  Future<void> _save() async {
    final validForm = _formKey.currentState!.validate();
    final validTime = _end > _start;
    setState(() => _timeError = validTime ? null : context.s.endAfterStart);
    if (!validForm || !validTime || _saving) return;

    final rawMax = _maxAbsences.text.trim();
    final parsedMax = rawMax.isEmpty ? null : int.tryParse(rawMax);

    final draft = CourseDraft(
      name: _name.text.trim(),
      lecturer: nullIfBlank(_lecturer.text),
      room: nullIfBlank(_room.text),
      dayOfWeek: _day,
      startMinute: _start,
      endMinute: _end,
      color: _color,
      absentCount: _absentCount,
      maxAbsences: parsedMax,
    );
    setState(() => _saving = true);
    try {
      // Bentrok dengan matkul lain hanya peringatan: pengguna boleh tetap menyimpan.
      final conflicts = findCourseConflicts(
        draft,
        ref.read(coursesControllerProvider).value ?? const [],
        excludeId: widget.courseId,
      );
      if (conflicts.isNotEmpty) {
        final s = context.s;
        final list = conflicts
            .map((c) => '• ${c.name} (${formatMinute(c.startMinute)}–${formatMinute(c.endMinute)})')
            .join('\n');
        final proceed = await showConfirmDialog(
          context,
          title: s.scheduleConflictTitle,
          body: s.scheduleConflictBody(s.dayNames[draft.dayOfWeek - 1], list),
          confirmLabel: s.saveAnyway,
          cancelLabel: s.changeSchedule,
          icon: Icons.event_busy_rounded,
          destructive: false,
        );
        if (!proceed || !mounted) return;
      }
      final ctrl = ref.read(coursesControllerProvider.notifier);
      if (_isEdit) {
        await ctrl.edit(widget.courseId!, draft);
      } else {
        await ctrl.add(draft);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.s.saveFailed)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: context.s.deleteCourseTitle,
      body: context.s.deleteCourseBody,
      confirmLabel: context.s.delete,
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(coursesControllerProvider.notifier).remove(widget.courseId!);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.s.deleteFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isEdit) _fill(ref.watch(coursesControllerProvider).value ?? const []);
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final swatches = [...courseColors, ?_legacyColor];
    final s = context.s;
    return FormScaffold(
      title: _isEdit ? s.editCourse : s.newCourse,
      submitLabel: s.save,
      onSubmit: _save,
      saving: _saving,
      secondary: _isEdit
          ? AppButton(label: s.deleteCourse, variant: AppButtonVariant.danger, onPressed: _saving ? null : _delete)
          : null,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: s.nameField),
              validator: (v) => requiredText(v, max: 100),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _lecturer,
              decoration: InputDecoration(labelText: s.lecturer),
              validator: (v) => optionalText(v, max: 100),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _room,
              decoration: InputDecoration(labelText: s.room),
              validator: (v) => optionalText(v, max: 50),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<int>(
              initialValue: _day,
              decoration: InputDecoration(labelText: s.dayField),
              items: [for (var i = 0; i < 7; i++) DropdownMenuItem(value: i + 1, child: Text(s.dayNames[i]))],
              onChanged: (v) => setState(() => _day = v ?? 1),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _TimeField(label: s.startTime, minute: _start, onTap: () => _pickTime(true)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimeField(label: s.endTime, minute: _end, onTap: () => _pickTime(false)),
                ),
              ],
            ),
            if (_timeError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 12),
                child: Text(_timeError!, style: text.bodySmall!.copyWith(color: cc.red)),
              ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.absent,
                        style: text.labelLarge?.copyWith(color: cc.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: cc.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: cc.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(s.timesCount(_absentCount), style: text.bodyMedium),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _MiniCircleButton(
                                  icon: Icons.remove_rounded,
                                  bg: cc.primarySoft,
                                  fg: cc.primary,
                                  onTap: _absentCount > 0 ? () => setState(() => _absentCount--) : null,
                                ),
                                const SizedBox(width: 6),
                                _MiniCircleButton(
                                  icon: Icons.add_rounded,
                                  bg: cc.primary,
                                  fg: cc.onPrimary,
                                  onTap: () => setState(() => _absentCount++),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.absenceLimit,
                        style: text.labelLarge?.copyWith(color: cc.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _maxAbsences,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: cc.card,
                          hintText: s.absenceLimitHint,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: cc.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: cc.primary, width: 1.5),
                          ),
                        ),
                        validator: (v) {
                          final trimmed = v?.trim() ?? '';
                          if (trimmed.isEmpty) return null;
                          final n = int.tryParse(trimmed);
                          if (n == null || n < 1 || n > 50) return s.number1to50;
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(s.color, style: text.labelLarge),
            const SizedBox(height: 4),
            Wrap(
              children: [
                for (final c in swatches)
                  _Swatch(
                    key: ValueKey('swatch-${c.toRadixString(16)}'),
                    argb: c,
                    selected: c == _color,
                    onTap: () => setState(() => _color = c),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCircleButton extends StatelessWidget {
  const _MiniCircleButton({required this.icon, required this.bg, required this.fg, required this.onTap});

  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: enabled ? bg : bg.withValues(alpha: 0.4),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(icon, size: 16, color: enabled ? fg : fg.withValues(alpha: 0.4)),
        ),
      ),
    );
  }
}

/// Swatch bulat 34 px (target sentuh 48); terpilih bercincin `primary` 2.5 px.
class _Swatch extends StatelessWidget {
  const _Swatch({super.key, required this.argb, required this.selected, required this.onTap});

  final int argb;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return Semantics(
      button: true,
      selected: selected,
      label: context.s.color,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(argb),
                border: selected
                    ? Border.all(color: cc.primary, width: 2.5, strokeAlign: BorderSide.strokeAlignOutside)
                    : null,
              ),
              child: selected ? Icon(Icons.check_rounded, size: 18, color: Color(foregroundOn(argb))) : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({required this.label, required this.minute, required this.onTap});

  final String label;
  final int minute;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.schedule_rounded)),
        child: Text(formatMinute(minute)),
      ),
    );
  }
}