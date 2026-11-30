import 'package:material_ui/material_ui.dart';

import 'app_button.dart';
import 'top_bar.dart';

/// Kerangka layar form: top bar Back, isi scroll (padding 20), tombol utama
/// menempel di bawah (ikut naik di atas keyboard), `secondary` di atasnya.
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.submitLabel,
    required this.onSubmit,
    this.saving = false,
    this.actions = const [],
    this.secondary,
  });

  final String title;
  final Widget body;
  final String submitLabel;
  final VoidCallback? onSubmit;
  final bool saving;
  final List<Widget> actions;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title, actions: actions),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: body),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (secondary != null) ...[secondary!, const SizedBox(height: 12)],
                  AppButton(label: submitLabel, onPressed: onSubmit, loading: saving),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
