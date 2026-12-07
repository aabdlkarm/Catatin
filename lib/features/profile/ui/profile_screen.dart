import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/app_fab.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/icon_tile.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../../core/validation.dart';
import '../../backup/domain/backup.dart';
import '../../backup/ui/backup_actions.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/ui/appearance_sheet.dart';
import '../../settings/ui/settings_controller.dart';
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
      if (context.mounted) _snack(context, context.s.saveFailed);
    }
  }

  Future<void> _photo(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(profileControllerProvider.notifier).changePhoto();
    } catch (_) {
      if (context.mounted) _snack(context, context.s.saveFailed);
    }
  }

  Future<void> _language(BuildContext context, WidgetRef ref) async {
    final current = ref.read(settingsControllerProvider).language;
    final picked = await showModalBottomSheet<AppLanguage>(
      context: context,
      backgroundColor: context.cc.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 20, 8, 12),
          child: RadioGroup<AppLanguage>(
            groupValue: current,
            onChanged: (l) => Navigator.pop(ctx, l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(ctx.s.chooseLanguage, style: Theme.of(ctx).textTheme.titleLarge),
                ),
                for (final l in AppLanguage.values)
                  RadioListTile<AppLanguage>(
                    key: ValueKey('lang-${l.code}'),
                    value: l,
                    title: Text(l.nativeName),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null || picked == current) return;
    try {
      await ref.read(settingsControllerProvider.notifier).setLanguage(picked);
    } catch (_) {
      if (context.mounted) _snack(context, context.s.saveFailed);
    }
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final s = context.s;
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (await ref.read(backupActionsProvider).export()) {
        messenger.showSnackBar(SnackBar(content: Text(s.exportSuccess)));
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(s.exportFailed)));
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final s = context.s;
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(backupActionsProvider);
    final BackupData? data;
    try {
      data = await actions.pick();
    } on BackupException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.error == BackupError.tooNew ? s.importTooNew : s.importInvalid)));
      return;
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(s.importFailed)));
      return;
    }
    if (data == null || !context.mounted) return;
    final ok = await showConfirmDialog(
      context,
      title: s.importConfirmTitle,
      body: s.importConfirmBody(
        s.backupSummary(
          data.rows('tasks').length,
          data.rows('courses').length,
          data.rows('flashcards').length,
          data.rows('notes').length,
        ),
      ),
      confirmLabel: s.importConfirm,
    );
    if (!ok) return;
    try {
      await actions.apply(data);
      // Bahasa bisa ikut berganti; ambil teks dari bahasa cadangan.
      messenger.showSnackBar(SnackBar(content: Text(S.current.importSuccess)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(s.importFailed)));
    }
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmDialog(
      context,
      title: context.s.signOutTitle,
      body: context.s.signOutBody,
      confirmLabel: context.s.signOut,
      showIcon: false,
    );
    if (!ok || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.s.signOutFailed;
    try {
      await ref.read(profileControllerProvider.notifier).signOut();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    final settings = ref.watch(settingsControllerProvider);
    final s = context.s;
    final cc = context.cc;
    return Scaffold(
      appBar: AppTopBar.title(s.profile),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(profileControllerProvider)),
        data: (p) => ListView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, navBottomPadding(context, withFab: false)),
          children: [
            _ProfileHero(profile: p, onPhoto: () => _photo(context, ref), onRename: () => _rename(context, ref, p)),
            const SizedBox(height: 24),
            _MenuSection(
              title: s.sectionLearning,
              items: [
                _MenuItem(
                  key: const ValueKey('menu-progress'),
                  icon: Icons.insights_rounded,
                  color: cc.primary,
                  title: s.progressMenu,
                  subtitle: s.progressMenuHint,
                  onTap: () => context.push('/progress'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _MenuSection(
              title: s.sectionPreferences,
              items: [
                _MenuItem(
                  key: const ValueKey('menu-language'),
                  icon: Icons.translate_rounded,
                  color: cc.blue,
                  title: s.language,
                  subtitle: settings.language.nativeName,
                  onTap: () => _language(context, ref),
                ),
                _MenuItem(
                  key: const ValueKey('menu-appearance'),
                  icon: Icons.palette_rounded,
                  color: cc.primary,
                  title: s.appearance,
                  subtitle: '${switch (settings.themeMode) {
                    AppThemeMode.system => s.themeSystem,
                    AppThemeMode.light => s.themeLight,
                    AppThemeMode.dark => s.themeDark,
                  }} · ${s.accentName(settings.accent.name)}',
                  onTap: () => showAppearanceSheet(context, onSaveFailed: () {
                    if (context.mounted) _snack(context, context.s.saveFailed);
                  }),
                ),
                _MenuItem(
                  key: const ValueKey('menu-notifications'),
                  icon: Icons.notifications_rounded,
                  color: cc.yellow,
                  title: s.notifications,
                  subtitle: settings.notificationsEnabled ? s.notificationsOn : s.notificationsOff,
                  onTap: () => context.push('/profile/notifications'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _MenuSection(
              title: s.sectionData,
              items: [
                _MenuItem(
                  key: const ValueKey('menu-export'),
                  icon: Icons.upload_file_rounded,
                  color: cc.pink,
                  title: s.exportData,
                  subtitle: s.exportDataHint,
                  onTap: () => _export(context, ref),
                ),
                _MenuItem(
                  key: const ValueKey('menu-import'),
                  icon: Icons.download_rounded,
                  color: cc.ink,
                  title: s.importData,
                  subtitle: s.importDataHint,
                  onTap: () => _import(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 24),
            AppButton(
              label: s.signOut,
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
                    message: context.s.changePhoto,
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
                tooltip: context.s.rename,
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
              Text(context.s.rename, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 18),
              TextFormField(
                controller: _ctrl,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(labelText: context.s.name),
                validator: (v) => requiredText(v, max: 100),
              ),
              const SizedBox(height: 20),
              AppButton(label: context.s.save, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}

/// Judul bagian + kartu berisi baris menu.
class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.title, required this.items});

  final String title;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 68, color: cc.border),
                items[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        child: Row(
          children: [
            // Ikon menu selalu putih; latarnya digelapkan bila perlu agar
            // tetap terbaca di semua aksen & mode (mis. merah di mode gelap).
            IconTile(icon: icon, color: backgroundForWhite(color), iconColor: cc.onPrimary, size: 40),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.labelLarge),
                  const SizedBox(height: 2),
                  Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodySmall),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cc.textSecondary),
          ],
        ),
      ),
    );
  }
}
