import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_card.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/course_dropdown.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../../core/validation.dart';
import '../../courses/ui/courses_controller.dart';
import '../domain/note.dart';
import 'notes_controller.dart';
import '../../../core/l10n/strings.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({super.key, this.noteId});

  /// null = catatan baru.
  final String? noteId;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();
  String? _courseId;
  String _savedTitle = '';
  bool _loaded = false;
  bool _busy = false;

  bool get _isEdit => widget.noteId != null;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  void _fill(List<Note> notes) {
    if (_loaded) return;
    final n = notes.where((n) => n.id == widget.noteId).firstOrNull;
    if (n == null) return;
    _loaded = true;
    _title.text = n.title;
    _savedTitle = n.title;
    _content.text = n.content;
    _courseId = n.courseId;
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _busy) return;
    setState(() => _busy = true);
    final draft = NoteDraft(
      title: _title.text,
      content: _content.text,
      courseId: sanitizeCourseId(ref.read(coursesControllerProvider), _courseId),
    );
    try {
      final ctrl = ref.read(notesControllerProvider.notifier);
      if (_isEdit) {
        await ctrl.edit(widget.noteId!, draft);
      } else {
        await ctrl.add(draft);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) _snack(context.s.saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    if (_busy) return;
    final ok = await showConfirmDialog(
      context,
      title: context.s.deleteNoteTitle,
      body: context.s.deleteNoteBody(_savedTitle),
      confirmLabel: context.s.delete,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(notesControllerProvider.notifier).remove(widget.noteId!);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) _snack(context.s.deleteFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isEdit) _fill(ref.watch(notesControllerProvider).value ?? const []);
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    // Field tanpa kotak: timpa border tema, pesan error tetap tampil.
    InputDecoration bare(String hint) => InputDecoration(
      hintText: hint,
      filled: false,
      isDense: true,
      contentPadding: EdgeInsets.zero,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
    );
    return Scaffold(
      appBar: AppTopBar.back(
        _isEdit ? s.note : s.newNote,
        actions: [
          if (_isEdit)
            TopBarAction(icon: Icons.delete_outline_rounded, tooltip: s.delete, color: cc.red, onPressed: _delete),
          TopBarAction(icon: Icons.check_rounded, tooltip: s.save, color: cc.primary, onPressed: _save),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextFormField(
              key: const ValueKey('note-title'),
              controller: _title,
              style: text.headlineSmall,
              decoration: bare(s.noteTitleHint)
                  .copyWith(hintStyle: text.headlineSmall!.copyWith(color: cc.textSecondary.withValues(alpha: 0.6))),
              validator: (v) => requiredText(v, max: 200),
            ),
            const SizedBox(height: 16),
            CourseDropdown(value: _courseId, onChanged: (v) => setState(() => _courseId = v)),
            const SizedBox(height: 16),
            AppCard(
              radius: 24,
              padding: const EdgeInsets.all(18),
              child: TextFormField(
                key: const ValueKey('note-content'),
                controller: _content,
                minLines: 12,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                style: text.bodyMedium,
                decoration: bare(s.startWriting)
                    .copyWith(hintStyle: text.bodyMedium!.copyWith(color: cc.textSecondary)),
                validator: (v) => (v?.length ?? 0) > 20000 ? s.maxChars(20000) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
