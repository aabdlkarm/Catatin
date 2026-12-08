import 'package:catatin_app/core/format.dart';
import 'package:catatin_app/core/l10n/strings.dart';
import 'package:catatin_app/core/validation.dart';
import 'package:catatin_app/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    await initializeDateFormatting('en_US');
    await initializeDateFormatting('zh_CN');
  });
  tearDown(() => S.current = S.id);

  test('tiga bahasa memberi teks berbeda, default Indonesia', () {
    expect(S.current.lang, AppLanguage.id);
    expect(S.id.save, 'Simpan');
    expect(S.en.save, 'Save');
    expect(S.zh.save, '保存');
    expect(S.en.taskCount(1), '1 task');
    expect(S.en.taskCount(3), '3 tasks');
    expect(S.zh.taskCount(3), '3 项任务');
    expect(S.id.dayNames.first, 'Senin');
    expect(S.en.dayNames.first, 'Monday');
    expect(S.zh.dayNames.first, '星期一');
  });

  test('format tanggal dan validasi ikut S.current', () {
    final d = DateTime(2026, 11, 24, 13);
    expect(formatDue(d), 'Sel, 24 Nov 13:00');
    expect(requiredText('', max: 5), 'Wajib diisi');

    S.current = S.en;
    expect(formatDue(d), 'Tue, 24 Nov 13:00');
    expect(requiredText('', max: 5), 'Required');
    expect(formatEdited(DateTime(2026, 11, 23, 8), DateTime(2026, 11, 23, 10)), 'Edited 2 hours ago');

    S.current = S.zh;
    expect(formatDue(d), isNotEmpty);
    expect(requiredText('', max: 5), '必填');
    expect(formatEdited(DateTime(2026, 11, 23, 8), DateTime(2026, 11, 23, 10)), '2 小时前编辑');
  });

  test('leadTime', () {
    expect(S.id.leadTime(0), 'Tepat waktu');
    expect(S.id.leadTime(15), '15 menit');
    expect(S.en.leadTime(60), '1 hour');
    expect(S.en.leadTime(1440), '1 day');
    expect(S.zh.leadTime(15), '15 分钟');
    expect(S.zh.leadTime(60), '1 小时');
  });

  test('AppLanguage.fromCode jatuh ke Indonesia', () {
    expect(AppLanguage.fromCode('en'), AppLanguage.en);
    expect(AppLanguage.fromCode('zh'), AppLanguage.zh);
    expect(AppLanguage.fromCode('xx'), AppLanguage.id);
    expect(AppLanguage.fromCode(null), AppLanguage.id);
  });

  test('AppSettings JSON bolak-balik; nilai asing kembali ke default', () {
    const s = AppSettings(language: AppLanguage.en, taskLeadMinutes: 1440, classRemindersEnabled: false);
    expect(AppSettings.fromJson(s.toJson()), s);
    const sZh = AppSettings(language: AppLanguage.zh);
    expect(AppSettings.fromJson(sZh.toJson()), sZh);
    final odd = AppSettings.fromJson({'language': 'fr', 'task_lead_minutes': 7, 'class_lead_minutes': 'x'});
    expect(odd, const AppSettings());
  });

  test('AppSettings tema bolak-balik; nilai asing kembali ke sistem/ungu', () {
    const s = AppSettings(themeMode: AppThemeMode.dark, accent: AppAccent.teal);
    expect(AppSettings.fromJson(s.toJson()), s);
    final odd = AppSettings.fromJson({'theme_mode': 'neon', 'accent': 42});
    expect(odd.themeMode, AppThemeMode.system);
    expect(odd.accent, AppAccent.violet);
  });
}