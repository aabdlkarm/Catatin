import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_fab.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../../core/validation.dart';
import '../domain/profile.dart';
import 'profile_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _snack(BuildContext context, String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _rename(BuildContext context, WidgetRef ref, Profile p) async {
    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.cc.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _NameSheet(initial: p.fullName),
    );
    if (name == null) return;
    try {
      await ref.read(profileControllerProvider.notifier).rename(name);
    } catch (_) {
      if (context.mounted) _snack(context, 'Gagal menyimpan. Coba lagi.');
    }
  }

  Future<void> _photo(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(profileControllerProvider.notifier).changePhoto();
    } catch (_) {
      if (context.mounted) _snack(context, 'Gagal menyimpan. Coba lagi.');
    }
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Keluar dari Catatin?',
      body: 'Datamu tetap tersimpan di perangkat ini. Tekan Mulai untuk masuk lagi.',
      confirmLabel: 'Keluar',
      showIcon: false,
    );
    if (!ok || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(profileControllerProvider.notifier).signOut();
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Gagal keluar. Coba lagi.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    return Scaffold(
      appBar: AppTopBar.title('Profil'),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(profileControllerProvider)),
        data: (p) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, kNavClearance),
          children: [
            _ProfileHero(profile: p, onPhoto: () => _photo(context, ref), onRename: () => _rename(context, ref, p)),
            const SizedBox(height: 24),
            AppButton(
              label: 'Keluar',
              variant: AppButtonVariant.danger,
              icon: const Icon(Icons.logout_rounded),
              onPressed: () => _signOut(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu hero profil (UI-PROF-1).
class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.profile, required this.onPhoto, required this.onRename});

  final Profile profile;
  final VoidCallback onPhoto;
  final VoidCallback onRename;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final path = profile.avatarPath;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      decoration: BoxDecoration(
        gradient: cc.primaryGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [cc.floatingShadow],
      ),
      child: Column(
        children: [
          SizedBox(
            width: 104,
            height: 104,
            child: Stack(
              children: [
                Container(
                  width: 104,
                  height: 104,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: cc.card, shape: BoxShape.circle),
                  child: CircleAvatar(
                    backgroundColor: cc.primarySoft,
                    foregroundImage: path == null ? null : FileImage(File(path)),
                    onForegroundImageError: path == null ? null : (_, _) {},
                    child: Text(profile.initials, style: text.headlineSmall!.copyWith(color: cc.primaryStrong)),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Tooltip(
                    message: 'Ganti foto',
                    child: Material(
                      color: cc.card,
                      shape: const CircleBorder(),
                      elevation: 2,
                      shadowColor: cc.cardShadow.color,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onPhoto,
                        child: SizedBox.square(
                          dimension: 36,
                          child: Icon(Icons.photo_camera_outlined, size: 18, color: cc.primaryStrong),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 48), // penyeimbang tombol ubah agar nama tetap di tengah
              Flexible(
                child: Text(
                  profile.fullName,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge!.copyWith(color: cc.onPrimary),
                ),
              ),
              IconButton(
                tooltip: 'Ubah nama',
                icon: Icon(Icons.edit_outlined, size: 20, color: cc.onPrimary),
                onPressed: onRename,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet ubah nama (UI-PROF-3).
class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.initial});

  final String initial;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _ctrl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) Navigator.pop(context, _ctrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 24, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Ubah nama', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 18),
              TextFormField(
                controller: _ctrl,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(labelText: 'Nama'),
                validator: (v) => requiredText(v, max: 100),
              ),
              const SizedBox(height: 20),
              AppButton(label: 'Simpan', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
