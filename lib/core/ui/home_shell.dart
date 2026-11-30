import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app_fab.dart';
import 'floating_nav_bar.dart';
import 'theme/catatin_colors.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final page = context.cc.page;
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
