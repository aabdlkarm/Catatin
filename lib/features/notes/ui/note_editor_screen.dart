import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/course_dropdown.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../../core/validation.dart';
import '../../courses/ui/courses_controller.dart';
import '../data/attachment_picker.dart';
import '../data/attachment_store.dart';
import '../domain/note.dart';
import '../domain/note_attachment.dart';
import 'attachment_section.dart';
import 'note_template_picker.dart';
import 'notes_controller.dart';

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
  bool _pinned = false;
  bool _loaded = false;
  bool _busy = false;

  List<NoteAttachment> _attachments = [];

  /// Lampiran yang ditambahkan di sesi ini. Dibuang lagi bila catatan tidak jadi disimpan.
  final _fresh = <NoteAttachment>[];
  AttachmentStore? _attachmentStore;
  bool _committed = false;

  bool get _isEdit => widget.noteId != null;

  @override
  void dispose() {
    if (!_committed && _fresh.isNotEmpty) unawaited(_attachmentStore?.deleteAll([..._fresh]));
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
    _pinned = n.pinned;
    _attachments = [...n.attachments];
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _busy) return;
    setState(() => _busy = true);
    final draft = NoteDraft(
      title: _title.text,
      content: _content.text,
      courseId: sanitizeCourseId(ref.read(coursesControllerProvider), _courseId),
      attachments: List.of(_attachments),
      pinned: _pinned,
    );
    try {
      final ctrl = ref.read(notesControllerProvider.notifier);
      if (_isEdit) {
        await ctrl.edit(widget.noteId!, draft);
      } else {
        await ctrl.add(draft);
      }
      _committed = true;
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) _snack(context.s.saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addAttachments(AttachmentSource source) async {
    if (_busy) return;
    final s = context.s;
    if (_attachments.length >= maxAttachmentsPerNote) {
      _snack(s.attachmentLimit(maxAttachmentsPerNote));
      return;
    }
    setState(() => _busy = true);
    try {
      final picker = ref.read(attachmentPickerProvider);
      final picked = switch (source) {
        AttachmentSource.gallery => await picker.pickPhotos(),
        AttachmentSource.camera => [?await picker.takePhoto()],
        AttachmentSource.file => await picker.pickFiles(),
      };
      final AttachmentStore store = ref.read(attachmentStoreProvider);
      _attachmentStore = store;
      String? tooLarge;
      var overLimit = false;
      var failed = false;
      for (final p in picked) {
        if (_attachments.length >= maxAttachmentsPerNote) {
          overLimit = true;
          break;
        }
        try {
          final a = await store.add(name: p.name, bytes: p.open());
          if (!mounted) {
            await store.delete(a);
            return;
          }
          _attachments.add(a);
          _fresh.add(a);
        } on AttachmentTooLarge catch (e) {
          tooLarge = e.name;
        } on Object {
          failed = true;
        }
      }
      if (!mounted) return;
      if (tooLarge != null) {
        _snack(s.attachmentTooLarge(tooLarge, maxAttachmentBytes ~/ (1024 * 1024)));
      } else if (overLimit) {
        _snack(s.attachmentLimit(maxAttachmentsPerNote));
      } else if (failed) {
        _snack(s.attachmentAddFailed);
      }
    } on Object {
      if (mounted) _snack(context.s.attachmentAddFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _removeAttachment(NoteAttachment a) {
    setState(() => _attachments.remove(a));
    if (_fresh.remove(a)) unawaited(_attachmentStore?.delete(a));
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
          TopBarAction(
            icon: _pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
            tooltip: _pinned ? s.unpinNote : s.pinNote,
            color: _pinned ? cc.primary : cc.textSecondary,
            onPressed: () => setState(() => _pinned = !_pinned),
          ),
          if (_isEdit)
            TopBarAction(icon: Icons.delete_outline_rounded, tooltip: s.delete, color: cc.red, onPressed: _delete),
          TopBarAction(icon: Icons.check_rounded, tooltip: s.save, color: cc.primary, onPressed: _save),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 32 + MediaQuery.viewPaddingOf(context).bottom),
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
            const SizedBox(height: 14),
            NoteTemplatePicker(
              bodyController: _content,
              titleController: _title,
            ),
            const SizedBox(height: 14),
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
            const SizedBox(height: 20),
            AttachmentSection(
              attachments: _attachments,
              enabled: !_busy,
              onAdd: _addAttachments,
              onRemove: _removeAttachment,
            ),
          ],
        ),
      ),
    );
  }
}