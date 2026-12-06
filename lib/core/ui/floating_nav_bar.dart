import 'package:material_ui/material_ui.dart';

import 'theme/catatin_colors.dart';
import '../l10n/strings.dart';

/// Lima tab tetap (HOME-1), urutan ini. Label pertama = kunci stabil
/// (dipakai `ValueKey`), label tampilan diambil dari [navLabel].
const navItems = [
  ('Tugas', Icons.checklist_rounded),
  ('Kalender', Icons.calendar_month_rounded),
  ('Flashcard', Icons.style_rounded),
  ('Notes', Icons.sticky_note_2_rounded),
  ('Profil', Icons.person_rounded),
];

String navLabel(S s, int i) => [s.navTasks, s.navCalendar, s.navFlashcards, s.navNotes, s.navProfile][i];

/// CMP-1: kartu putih radius 24 + `cardShadow` berisi 5 tab.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({super.key, required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return Container(
      height: 72,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: cc.card, borderRadius: BorderRadius.circular(24), boxShadow: [cc.cardShadow]),
      child: Row(
        children: [
          for (var i = 0; i < navItems.length; i++)
            Expanded(
              child: NavTab(
                key: ValueKey('nav-${navItems[i].$1}'),
                label: navLabel(context.s, i),
                icon: navItems[i].$2,
                selected: i == currentIndex,
                onTap: () => onSelect(i),
              ),
            ),
        ],
      ),
    );
  }
}

/// Satu tab: aktif = pil `primaryGradient` dengan ikon + label putih.
class NavTab extends StatelessWidget {
  const NavTab({super.key, required this.label, required this.icon, required this.selected, required this.onTap});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final fg = selected ? cc.onPrimary : cc.textSecondary;
    final radius = BorderRadius.circular(18);
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          gradient: selected ? cc.primaryGradient : null,
          borderRadius: radius,
          boxShadow: selected ? [cc.floatingShadow] : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
              // Diskalakan turun bila layar sempit / teks diperbesar.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 22, color: fg),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        color: fg,
                        letterSpacing: 0,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
