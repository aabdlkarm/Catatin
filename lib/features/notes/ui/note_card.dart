import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../courses/domain/course.dart';
import '../domain/note.dart';

/// Kartu catatan (UI-NOTE-1): judul, tombol semat, 2 baris isi, chip matkul + waktu ubah.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    this.course,
    required this.now,
    required this.onTap,
    this.onTogglePin,
  });

  final Note note;
  final Course? course;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback? onTogglePin;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final content = note.content.trim();
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleMedium),
              ),
              if (onTogglePin != null) ...[
                const SizedBox(width: 8),
                Tooltip(
                  message: note.pinned ? s.unpinNote : s.pinNote,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onTogglePin,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        note.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                        size: 18,
                        color: note.pinned ? cc.primary : cc.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (content.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              note.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium!.copyWith(color: cc.textSecondary),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (course != null)
                Flexible(
                  child: Chip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    label: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: Text(course!.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    labelStyle: text.bodySmall!.copyWith(color: cc.primaryStrong, fontWeight: FontWeight.w600),
                  ),
                ),
              if (note.attachments.isNotEmpty) ...[
                if (course != null) const SizedBox(width: 8),
                Icon(Icons.attach_file_rounded, size: 16, color: cc.textSecondary),
                Text('${note.attachments.length}', style: text.bodySmall),
              ],
              const Spacer(),
              const SizedBox(width: 8),
              Text(formatEdited(note.updatedAt, now), style: text.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}