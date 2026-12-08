import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/icon_tile.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../data/attachment_picker.dart';
import '../data/attachment_store.dart';
import '../domain/note_attachment.dart';

/// Dari mana lampiran baru diambil.
enum AttachmentSource { gallery, camera, file }

IconData _iconFor(AttachmentKind kind) => switch (kind) {
  AttachmentKind.image => Icons.image_outlined,
  AttachmentKind.pdf => Icons.picture_as_pdf_outlined,
  AttachmentKind.word => Icons.description_outlined,
  AttachmentKind.slides => Icons.slideshow_outlined,
  AttachmentKind.sheet => Icons.table_chart_outlined,
  AttachmentKind.other => Icons.insert_drive_file_outlined,
};

/// Bagian "Lampiran" di editor catatan: foto sebagai kotak kecil, berkas lain
/// sebagai baris (ikon, nama, ukuran). Ketuk untuk membuka, silang untuk membuang.
class AttachmentSection extends ConsumerWidget {
  const AttachmentSection({
    super.key,
    required this.attachments,
    required this.onAdd,
    required this.onRemove,
    this.enabled = true,
  });

  final List<NoteAttachment> attachments;
  final ValueChanged<AttachmentSource> onAdd;
  final ValueChanged<NoteAttachment> onRemove;
  final bool enabled;

  Future<void> _chooseSource(BuildContext context) async {
    final s = context.s;
    final source = await showModalBottomSheet<AttachmentSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('attach-gallery'),
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(s.attachPhotoGallery),
              onTap: () => Navigator.of(ctx).pop(AttachmentSource.gallery),
            ),
            ListTile(
              key: const ValueKey('attach-camera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(s.attachTakePhoto),
              onTap: () => Navigator.of(ctx).pop(AttachmentSource.camera),
            ),
            ListTile(
              key: const ValueKey('attach-file'),
              leading: const Icon(Icons.attach_file_rounded),
              title: Text(s.attachFile),
              onTap: () => Navigator.of(ctx).pop(AttachmentSource.file),
            ),
          ],
        ),
      ),
    );
    if (source != null) onAdd(source);
  }

  Future<void> _open(BuildContext context, WidgetRef ref, NoteAttachment a) async {
    final path = ref.read(attachmentStoreProvider).fileOf(a).path;
    var opened = false;
    try {
      opened = await ref.read(attachmentOpenerProvider)(path);
    } on Object {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.s.cannotOpenFile)));
    }
  }

  void _view(BuildContext context, WidgetRef ref, NoteAttachment a) {
    final file = ref.read(attachmentStoreProvider).fileOf(a);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AttachmentImageViewer(file: file, title: a.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final images = [
      for (final a in attachments)
        if (a.isImage) a,
    ];
    final files = [
      for (final a in attachments)
        if (!a.isImage) a,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                attachments.isEmpty ? s.attachments : '${s.attachments} (${attachments.length})',
                style: text.titleMedium,
              ),
            ),
            TextButton.icon(
              key: const ValueKey('attachment-add'),
              onPressed: enabled ? () => _chooseSource(context) : null,
              icon: const Icon(Icons.add_rounded),
              label: Text(s.addAttachment),
            ),
          ],
        ),
        if (attachments.isEmpty) Text(s.attachmentsHint, style: text.bodySmall!.copyWith(color: cc.textSecondary)),
        if (images.isNotEmpty) ...[
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in images)
                _Thumbnail(
                  key: ValueKey('attachment-${a.id}'),
                  attachment: a,
                  onTap: () => _view(context, ref, a),
                  onRemove: () => onRemove(a),
                ),
            ],
          ),
        ],
        if (files.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (final a in files)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _FileTile(
                key: ValueKey('attachment-${a.id}'),
                attachment: a,
                onTap: () => _open(context, ref, a),
                onRemove: () => onRemove(a),
              ),
            ),
        ],
      ],
    );
  }
}

class _Thumbnail extends ConsumerWidget {
  const _Thumbnail({super.key, required this.attachment, required this.onTap, required this.onRemove});

  final NoteAttachment attachment;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  static const _size = 88.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cc = context.cc;
    final file = ref.read(attachmentStoreProvider).fileOf(attachment);
    final radius = BorderRadius.circular(14);
    return SizedBox.square(
      dimension: _size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: attachment.name,
              button: true,
              child: ClipRRect(
                borderRadius: radius,
                child: InkWell(
                  onTap: onTap,
                  child: Image.file(
                    file,
                    fit: BoxFit.cover,
                    cacheWidth: 264,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: cc.primarySoft,
                      child: Icon(Icons.broken_image_outlined, color: cc.textSecondary),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(top: 4, right: 4, child: _RemoveButton(onPressed: onRemove)),
        ],
      ),
    );
  }
}

class _RemoveButton extends StatelessWidget {
  const _RemoveButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return Tooltip(
      message: context.s.removeAttachment,
      child: Material(
        color: cc.card,
        shape: CircleBorder(side: BorderSide(color: cc.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Icon(Icons.close_rounded, size: 16, color: cc.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _FileTile extends ConsumerWidget {
  const _FileTile({super.key, required this.attachment, required this.onTap, required this.onRemove});

  final NoteAttachment attachment;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final missing = !ref.read(attachmentStoreProvider).fileOf(attachment).existsSync();
    final ext = attachment.extension.toUpperCase();
    final info = [if (ext.isNotEmpty) ext, formatBytes(attachment.sizeBytes)].join(' · ');
    return AppCard(
      onTap: missing ? null : onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          IconTile(icon: _iconFor(attachment.kind), color: cc.primarySoft, iconColor: cc.primaryStrong, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(attachment.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  missing ? s.attachmentMissing : info,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall!.copyWith(color: missing ? cc.red : cc.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: s.removeAttachment,
            onPressed: onRemove,
            icon: Icon(Icons.close_rounded, color: cc.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Foto layar penuh: cubit untuk memperbesar.
class AttachmentImageViewer extends StatelessWidget {
  const AttachmentImageViewer({super.key, required this.file, required this.title});

  final File file;
  final String title;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return Scaffold(
      appBar: AppTopBar.back(title),
      body: InteractiveViewer(
        minScale: 1,
        maxScale: 5,
        child: Center(
          child: Image.file(
            file,
            errorBuilder: (_, _, _) => Icon(Icons.broken_image_outlined, size: 48, color: cc.textSecondary),
          ),
        ),
      ),
    );
  }
}
