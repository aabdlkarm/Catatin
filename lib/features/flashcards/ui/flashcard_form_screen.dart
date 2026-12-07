import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/course_dropdown.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/form_scaffold.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../../core/validation.dart';
import '../../courses/ui/courses_controller.dart';
import '../domain/flashcard.dart';
import 'flashcards_controller.dart';

/// Form tambah kartu, atau ubah kartu bila [cardId] diisi.
/// Mengubah isi kartu tidak mengubah jadwal pengulangannya.
class FlashcardFormScreen extends ConsumerStatefulWidget {
  const FlashcardFormScreen({super.key, this.cardId});

  /// null = kartu baru.
  final String? cardId;

  @override
  ConsumerState<FlashcardFormScreen> createState() => _FlashcardFormScreenState();
}

class _FlashcardFormScreenState extends ConsumerState<FlashcardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _front = TextEditingController();
  final _back = TextEditingController();
  late String? _courseId = ref.read(flashcardFilterProvider);
  Flashcard? _original;
  bool _saving = false;

  bool get _isEdit => widget.cardId != null;

  @override
  void dispose() {
    _front.dispose();
    _back.dispose();
    super.dispose();
  }

  void _fill(Flashcard f) {
    if (_original != null) return;
    _original = f;
    _front.text = f.front;
    _back.text = f.back;
    _courseId = f.courseId;
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final draft = FlashcardDraft(
      front: _front.text,
      back: _back.text,
      courseId: sanitizeCourseId(ref.read(coursesControllerProvider), _courseId),
    );
    try {
      final ctrl = ref.read(flashcardsControllerProvider.notifier);
      if (_isEdit) {
        await ctrl.edit(widget.cardId!, draft);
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
    final f = _original;
    if (f == null || _saving) return;
    final ok = await showConfirmDialog(
      context,
      title: context.s.deleteCardsTitle(1),
      body: context.s.deleteCardsBody,
      confirmLabel: context.s.delete,
    );
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(flashcardsControllerProvider.notifier).remove(f.id);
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
      final cards = ref.watch(flashcardsControllerProvider);
      final found = cards.value?.where((f) => f.id == widget.cardId).firstOrNull;
      if (found == null) {
        return Scaffold(
          appBar: AppTopBar.back(s.editCard),
          body: cards.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(flashcardsControllerProvider)),
            data: (_) => Center(
              child: Padding(padding: const EdgeInsets.all(24), child: Text(s.cardNotFound, textAlign: TextAlign.center)),
            ),
          ),
        );
      }
      _fill(found);
    }
    return FormScaffold(
      title: _isEdit ? s.editCard : s.newCard,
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
              controller: _front,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(labelText: s.frontField, alignLabelWithHint: true),
              validator: (v) => requiredText(v, max: 500),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _back,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(labelText: s.backField, alignLabelWithHint: true),
              validator: (v) => requiredText(v, max: 1000),
            ),
            const SizedBox(height: 18),
            CourseDropdown(value: _courseId, onChanged: (v) => setState(() => _courseId = v)),
          ],
        ),
      ),
    );
  }
}
