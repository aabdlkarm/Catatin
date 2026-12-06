import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/notifications/domain/notification_scheduler.dart';
import '../../features/settings/ui/settings_controller.dart';
import 'app_fab.dart';
import 'floating_nav_bar.dart';
import 'theme/catatin_colors.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  StreamSubscription<String>? _taps;

  @override
  void initState() {
    super.initState();
    final scheduler = ref.read(notificationSchedulerProvider);
    // Notifikasi yang diketuk membuka halaman terkait (tugas / kalender).
    _taps = scheduler.taps.listen(_open);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final launch = await scheduler.takeLaunchRoute();
      if (launch != null) _open(launch);
      // Android 13+: minta izin sekali saat pertama masuk bila pengingat aktif.
      if (mounted && ref.read(settingsControllerProvider).notificationsEnabled) {
        await scheduler.requestPermission().catchError((Object _) => false);
      }
    });
  }

  void _open(String route) {
    if (mounted) GoRouter.of(context).go(route);
  }

  @override
  void dispose() {
    _taps?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = context.cc.page;
    final shell = widget.shell;
    return Scaffold(
      extendBody: true,
      body: shell,
      bottomNavigationBar: DecoratedBox(
        // Konten di belakang nav memudar ke `page`.
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [page.withValues(alpha: 0), page],
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: kNavClearance,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: FloatingNavBar(
                currentIndex: shell.currentIndex,
                onSelect: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
