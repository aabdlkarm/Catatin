import 'package:material_ui/material_ui.dart';

import '../../features/courses/domain/course.dart';

/// CMP-7: kotak radius 14 berisi ikon; warna ikon default dari [foregroundOn].
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, required this.color, this.size = 48, this.iconColor});

  final IconData icon;
  final Color color;
  final double size;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
      alignment: Alignment.center,
      child: Icon(icon, size: size / 2, color: iconColor ?? Color(foregroundOn(color.toARGB32()))),
    );
  }
}
