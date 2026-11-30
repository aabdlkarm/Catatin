import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/course_dropdown.dart';
import '../../../core/ui/form_scaffold.dart';
import '../../../core/validation.dart';
import '../../courses/ui/courses_controller.dart';
import '../domain/flashcard.dart';
import 'flashcards_controller.dart';

class FlashcardFormScreen extends ConsumerStatefulWidget {
  const FlashcardFormScreen({super.key});

  @override
  ConsumerState<FlashcardFormScreen> createState() => _FlashcardFormScreenState();
}

class _FlashcardFormScreenState extends ConsumerState<FlashcardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _front = TextEditingController();
  final _back = TextEditingController();
  late String? _courseId = ref.read(flashcardFilterProvider);
  bool _saving = false;

  @override
  void dispose() {
    _front.dispose();
    _back.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(flashcardsControllerProvider.notifier)
          .add(
            FlashcardDraft(
              front: _front.text,
              back: _back.text,
              courseId: sanitizeCourseId(ref.read(coursesControllerProvider), _courseId),
            ),
          );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan. Coba lagi.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormScaffold(
      title: 'Kartu Baru',
      submitLabel: 'Simpan',
      onSubmit: _save,
      saving: _saving,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _front,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(labelText: 'Depan *', alignLabelWithHint: true),
              validator: (v) => requiredText(v, max: 500),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _back,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(labelText: 'Belakang *', alignLabelWithHint: true),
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
