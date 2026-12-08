import 'package:material_ui/material_ui.dart';

import 'app_button.dart';
import 'icon_tile.dart';
import 'theme/catatin_colors.dart';
import '../l10n/strings.dart';

/// CMP-11. Mengembalikan `true` hanya jika aksi ditekan; Batal / tutup = `false`.
///
/// Bawaannya dialog hapus (ikon tempat sampah, tombol merah). Untuk peringatan
/// biasa (mis. jadwal bentrok) pakai [destructive] `false` + [icon] sendiri.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  String? body,
  required String confirmLabel,
  bool showIcon = true,
  IconData icon = Icons.delete_outline,
  bool destructive = true,
  String? cancelLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final cc = ctx.cc;
      final text = Theme.of(ctx).textTheme;
      return Dialog(
        backgroundColor: cc.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showIcon) ...[
                IconTile(
                  icon: icon,
                  color: destructive ? cc.redSoft : cc.primarySoft,
                  iconColor: destructive ? cc.red : cc.primaryStrong,
                ),
                const SizedBox(height: 16),
              ],
              Text(title, textAlign: TextAlign.center, style: text.titleLarge),
              if (body != null) ...[
                const SizedBox(height: 8),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium!.copyWith(color: cc.textSecondary),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: cancelLabel ?? ctx.s.cancel,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => Navigator.of(ctx).pop(false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: destructive
                        ? _DestructiveButton(label: confirmLabel, onPressed: () => Navigator.of(ctx).pop(true))
                        : AppButton(label: confirmLabel, onPressed: () => Navigator.of(ctx).pop(true)),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}

/// Tombol merah penuh untuk aksi destruktif di dialog.
class _DestructiveButton extends StatelessWidget {
  const _DestructiveButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final radius = BorderRadius.circular(16);
    return SizedBox(
      height: 52,
      child: Material(
        color: cc.red,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge!.copyWith(color: cc.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
