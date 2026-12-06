import 'package:material_ui/material_ui.dart';

import 'theme/catatin_colors.dart';

/// Satu pilihan di [FilterChipBar].
class FilterOption<T> {
  const FilterOption(this.value, this.label, {this.color});

  final T value;
  final String label;

  /// Titik warna kecil di depan label (mis. warna matkul).
  final Color? color;
}

/// Baris chip filter cepat yang bisa digulir horizontal (CMP-14).
/// Beberapa grup dipisah garis tipis; tiap grup memilih satu nilai.
class FilterChipBar extends StatelessWidget {
  const FilterChipBar({super.key, required this.groups, this.padding = const EdgeInsets.fromLTRB(20, 4, 20, 8)});

  final List<Widget> groups;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (var i = 0; i < groups.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 24,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: cc.border,
              ),
            groups[i],
          ],
        ],
      ),
    );
  }
}

/// Grup chip pilihan tunggal.
class FilterChipGroup<T> extends StatelessWidget {
  const FilterChipGroup({super.key, required this.options, required this.selected, required this.onSelected});

  final List<FilterOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Builder(
            builder: (context) {
              final o = options[i];
              final on = o.value == selected;
              return ChoiceChip(
                key: ValueKey('filter-${o.value}'),
                avatar: o.color == null
                    ? null
                    : Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: o.color,
                          shape: BoxShape.circle,
                          border: on ? Border.all(color: cc.onPrimary, width: 1.5) : null,
                        ),
                      ),
                label: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 200),
                  child: Text(o.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                selected: on,
                onSelected: (_) => onSelected(o.value),
                labelStyle: text.labelLarge!.copyWith(color: on ? cc.onPrimary : cc.primaryStrong),
              );
            },
          ),
        ],
      ],
    );
  }
}
