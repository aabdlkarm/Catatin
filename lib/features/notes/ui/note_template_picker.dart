import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';

enum _TemplateApplyMode { replace, append }

class NoteTemplate {
  const NoteTemplate({
    required this.id,
    required this.icon,
    required this.labelId,
    required this.labelEn,
    required this.labelZh,
    required this.titleId,
    required this.titleEn,
    required this.titleZh,
    required this.bodyId,
    required this.bodyEn,
    required this.bodyZh,
  });

  final String id;
  final IconData icon;
  final String labelId;
  final String labelEn;
  final String labelZh;
  final String titleId;
  final String titleEn;
  final String titleZh;
  final String bodyId;
  final String bodyEn;
  final String bodyZh;

  String label(AppLanguage lang) => switch (lang) {
    AppLanguage.id => labelId,
    AppLanguage.en => labelEn,
    AppLanguage.zh => labelZh,
  };

  String defaultTitle(AppLanguage lang) => switch (lang) {
    AppLanguage.id => titleId,
    AppLanguage.en => titleEn,
    AppLanguage.zh => titleZh,
  };

  String body(AppLanguage lang) => switch (lang) {
    AppLanguage.id => bodyId,
    AppLanguage.en => bodyEn,
    AppLanguage.zh => bodyZh,
  };
}

const List<NoteTemplate> kDefaultNoteTemplates = [
  NoteTemplate(
    id: 'lecture',
    icon: Icons.menu_book_rounded,
    labelId: 'Catatan Kuliah',
    labelEn: 'Lecture Notes',
    labelZh: '课堂笔记',
    titleId: 'Pertemuan — ',
    titleEn: 'Lecture — ',
    titleZh: '课程笔记 — ',
    bodyId: '## Topik Utama\n- \n\n'
        '## Penjelasan & Konsep\n- \n\n'
        '## Contoh / Studi Kasus\n- \n\n'
        '## Rangkuman & Pertanyaan\n- ',
    bodyEn: '## Main Topic\n- \n\n'
        '## Key Concepts\n- \n\n'
        '## Examples / Case Study\n- \n\n'
        '## Summary & Questions\n- ',
    bodyZh: '## 核心主题\n- \n\n'
        '## 概念与讲解\n- \n\n'
        '## 示例 / 案例分析\n- \n\n'
        '## 总结与疑问\n- ',
  ),
  NoteTemplate(
    id: 'cornell',
    icon: Icons.view_sidebar_rounded,
    labelId: 'Metode Cornell',
    labelEn: 'Cornell Method',
    labelZh: '康奈尔笔记',
    titleId: 'Cornell — ',
    titleEn: 'Cornell — ',
    titleZh: '康奈尔 — ',
    bodyId: '## Kata Kunci / Pertanyaan\n- \n\n'
        '## Catatan Utama\n- \n\n'
        '## Ringkasan Singkat\n- ',
    bodyEn: '## Cues / Questions\n- \n\n'
        '## Main Notes\n- \n\n'
        '## Summary\n- ',
    bodyZh: '## 关键词 / 问题\n- \n\n'
        '## 课堂主笔记\n- \n\n'
        '## 简短总结\n- ',
  ),
  NoteTemplate(
    id: 'lab_meeting',
    icon: Icons.checklist_rounded,
    labelId: 'Praktikum / Kelompok',
    labelEn: 'Lab / Group Sync',
    labelZh: '实验 / 小组记录',
    titleId: 'Catatan Praktikum — ',
    titleEn: 'Lab Notes — ',
    titleZh: '实验记录 — ',
    bodyId: '## Tujuan\n- \n\n'
        '## Langkah & Hasil\n- \n\n'
        '## Kendala / Catatan Penting\n- \n\n'
        '## Tindak Lanjut (Action Items)\n- [ ] ',
    bodyEn: '## Objective\n- \n\n'
        '## Steps & Results\n- \n\n'
        '## Issues / Key Notes\n- \n\n'
        '## Action Items\n- [ ] ',
    bodyZh: '## 实验目的\n- \n\n'
        '## 步骤与结果\n- \n\n'
        '## 问题与重点记录\n- \n\n'
        '## 后续待办 (Action Items)\n- [ ] ',
  ),
];

class NoteTemplatePicker extends StatelessWidget {
  const NoteTemplatePicker({
    super.key,
    required this.bodyController,
    this.titleController,
  });

  final TextEditingController bodyController;
  final TextEditingController? titleController;

  String _t(AppLanguage lang, String id, String en, String zh) => switch (lang) {
    AppLanguage.id => id,
    AppLanguage.en => en,
    AppLanguage.zh => zh,
  };

  Future<void> _applyTemplate(
    BuildContext context,
    NoteTemplate template,
  ) async {
    final lang = context.s.lang;
    final templateBody = template.body(lang);
    final currentText = bodyController.text.trim();

    if (currentText.isEmpty) {
      bodyController.text = templateBody;
      if (titleController != null && titleController!.text.trim().isEmpty) {
        titleController!.text = template.defaultTitle(lang);
      }
      return;
    }

    final mode = await showDialog<_TemplateApplyMode>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t(lang, 'Gunakan Template?', 'Apply Template?', '使用模板？')),
        content: Text(
          _t(
            lang,
            'Catatan sudah berisi teks. Mau ganti isinya atau tambahkan di bawah?',
            'This note already has text. Replace it or append the template below?',
            '笔记中已有内容，要替换现有内容还是追加在下方？',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, _TemplateApplyMode.append),
            child: Text(_t(lang, 'Tambahkan', 'Append', '追加')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, _TemplateApplyMode.replace),
            child: Text(_t(lang, 'Ganti Isi', 'Replace', '替换')),
          ),
        ],
      ),
    );

    if (mode == _TemplateApplyMode.replace) {
      bodyController.text = templateBody;
    } else if (mode == _TemplateApplyMode.append) {
      bodyController.text = '$currentText\n\n$templateBody';
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.s.lang;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _t(lang, 'Template Cepat', 'Quick Templates', '快捷模板'),
          style: textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int i = 0; i < kDefaultNoteTemplates.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                ActionChip(
                  avatar: Icon(
                    kDefaultNoteTemplates[i].icon,
                    size: 16,
                    color: scheme.primary,
                  ),
                  label: Text(kDefaultNoteTemplates[i].label(lang)),
                  backgroundColor: scheme.surfaceContainerLow,
                  side: BorderSide(color: scheme.outlineVariant),
                  onPressed: () =>
                      _applyTemplate(context, kDefaultNoteTemplates[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}