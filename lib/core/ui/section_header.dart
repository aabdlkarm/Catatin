import 'package:material_ui/material_ui.dart';

import 'theme/catatin_colors.dart';

/// CMP-6: judul Subtitle + jumlah di kanan, titik 8 px opsional.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.meta, this.dot});

  final String title;
  final String? meta;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        if (dot != null) ...[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(title, style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        if (meta != null) ...[
          const SizedBox(width: 8),
          Text(meta!, style: text.bodySmall!.copyWith(color: context.cc.textSecondary)),
        ],
      ],
    );
  }
}
