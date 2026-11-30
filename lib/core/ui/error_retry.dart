import 'package:material_ui/material_ui.dart';

import 'app_button.dart';
import 'theme/catatin_colors.dart';

/// CMP-8: state gagal memuat dengan tombol "Coba lagi".
class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(color: cc.redSoft, borderRadius: BorderRadius.circular(24)),
              child: Icon(Icons.refresh_rounded, size: 36, color: cc.red),
            ),
            const SizedBox(height: 20),
            Text('Gagal memuat data.', textAlign: TextAlign.center, style: text.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Periksa koneksi internetmu, lalu coba lagi.',
              textAlign: TextAlign.center,
              style: text.bodyMedium!.copyWith(color: cc.textSecondary),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 200,
              child: AppButton(label: 'Coba lagi', variant: AppButtonVariant.secondary, onPressed: onRetry),
            ),
          ],
        ),
      ),
    );
  }
}
