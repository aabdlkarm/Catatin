import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'theme/catatin_colors.dart';
import '../l10n/strings.dart';

enum _TopBarStyle { title, back }

/// CMP-2: top bar tinggi 68, gaya Title (judul Display di kiri) atau Back
/// (tombol kembali + judul di tengah).
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar.title(this.title, {super.key, this.actions = const []}) : _style = _TopBarStyle.title;

  const AppTopBar.back(this.title, {super.key, this.actions = const []}) : _style = _TopBarStyle.back;

  final String title;
  final List<Widget> actions;
  final _TopBarStyle _style;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final actionRow = Row(mainAxisSize: MainAxisSize.min, children: _spaced(actions));

    final Widget content = switch (_style) {
      _TopBarStyle.title => Row(
        children: [
          Expanded(
            child: Text(title, style: text.headlineSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          if (actions.isNotEmpty) ...[const SizedBox(width: 12), actionRow],
        ],
      ),
      _TopBarStyle.back => Row(
        children: [
          TopBarAction(
            icon: Icons.arrow_back_rounded,
            tooltip: context.s.back,
            onPressed: () => Navigator.maybePop(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: text.titleLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          // Ruang kanan selebar tombol kembali agar judul tetap di tengah.
          ConstrainedBox(constraints: const BoxConstraints(minWidth: 44), child: actionRow),
        ],
      ),
    };

    return Material(
      color: cc.page,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 68,
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: content),
        ),
      ),
    );
  }
}

List<Widget> _spaced(List<Widget> items) => [
  for (var i = 0; i < items.length; i++) ...[if (i > 0) const SizedBox(width: 8), items[i]],
];

/// Tombol aksi top bar: 44×44 putih radius 14 + `cardShadow`.
class TopBarAction extends StatelessWidget {
  const TopBarAction({super.key, required this.icon, required this.tooltip, required this.onPressed, this.color});

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final radius = BorderRadius.circular(14);
    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(color: cc.card, borderRadius: radius, boxShadow: [cc.cardShadow]),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: SizedBox.square(dimension: 44, child: Icon(icon, size: 22, color: color ?? cc.textPrimary)),
          ),
        ),
      ),
    );
  }
}

/// CMP-2 gaya Greeting: avatar 44 + "Halo," dan nama.
class GreetingHeader extends StatelessWidget {
  const GreetingHeader({
    super.key,
    required this.name,
    this.avatarPath,
    required this.initials,
    this.actions = const [],
  });

  final String name;

  /// Path file foto lokal.
  final String? avatarPath;
  final String initials;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final hasName = name.trim().isNotEmpty;
    return SizedBox(
      height: 68,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: cc.primarySoft,
              foregroundImage: avatarPath == null ? null : FileImage(File(avatarPath!)),
              onForegroundImageError: avatarPath == null ? null : (_, _) {},
              child: Text(initials, style: text.labelLarge!.copyWith(color: cc.primaryStrong)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: hasName
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.s.hello, style: text.bodySmall),
                        Text('${name.trim()} 👋', style: text.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    )
                  : Text(context.s.helloAlone, style: text.titleLarge),
            ),
            if (actions.isNotEmpty) ...[const SizedBox(width: 12), ..._spaced(actions)],
          ],
        ),
      ),
    );
  }
}
