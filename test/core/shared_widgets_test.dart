import 'package:catatin_app/core/ui/app_button.dart';
import 'package:catatin_app/core/ui/app_card.dart';
import 'package:catatin_app/core/ui/app_fab.dart';
import 'package:catatin_app/core/ui/confirm_dialog.dart';
import 'package:catatin_app/core/ui/error_retry.dart';
import 'package:catatin_app/core/ui/icon_tile.dart';
import 'package:catatin_app/core/ui/section_header.dart';
import 'package:catatin_app/core/ui/states.dart';
import 'package:catatin_app/core/ui/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester t, Widget child) => t.pumpWidget(
  MaterialApp(
    theme: buildTheme(),
    home: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('ErrorRetry: copy dan Coba lagi', (t) async {
    var n = 0;
    await _pump(t, ErrorRetry(onRetry: () => n++));
    expect(find.text('Gagal memuat data.'), findsOneWidget);
    expect(find.text('Periksa koneksi internetmu, lalu coba lagi.'), findsOneWidget);
    await t.tap(find.text('Coba lagi'));
    expect(n, 1);
  });

  testWidgets('AppButton loading tidak bisa ditekan', (t) async {
    var n = 0;
    await _pump(
      t,
      Center(
        child: AppButton(label: 'Simpan', loading: true, onPressed: () => n++),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
    await t.tap(find.text('Simpan'));
    expect(n, 0);
  });

  testWidgets('AppButton aktif bisa ditekan, semua varian', (t) async {
    var n = 0;
    await _pump(
      t,
      Column(
        children: [for (final v in AppButtonVariant.values) AppButton(label: v.name, variant: v, onPressed: () => n++)],
      ),
    );
    for (final v in AppButtonVariant.values) {
      await t.tap(find.text(v.name));
    }
    expect(n, 3);
  });

  testWidgets('showConfirmDialog Batal=false, aksi=true', (t) async {
    late BuildContext ctx;
    await _pump(
      t,
      Builder(
        builder: (c) {
          ctx = c;
          return const SizedBox();
        },
      ),
    );
    bool? result;

    showConfirmDialog(ctx, title: 'Hapus kartu?', confirmLabel: 'Hapus').then((v) => result = v);
    await t.pumpAndSettle();
    expect(find.text('Hapus kartu?'), findsOneWidget);
    await t.tap(find.text('Batal'));
    await t.pumpAndSettle();
    expect(result, isFalse);

    showConfirmDialog(ctx, title: 'Hapus kartu?', confirmLabel: 'Hapus').then((v) => result = v);
    await t.pumpAndSettle();
    await t.tap(find.text('Hapus'));
    await t.pumpAndSettle();
    expect(result, isTrue);
  });

  testWidgets('showConfirmDialog ditutup di luar = false', (t) async {
    late BuildContext ctx;
    await _pump(
      t,
      Builder(
        builder: (c) {
          ctx = c;
          return const SizedBox();
        },
      ),
    );
    bool? result;
    showConfirmDialog(ctx, title: 'Keluar?', confirmLabel: 'Keluar', showIcon: false).then((v) => result = v);
    await t.pumpAndSettle();
    await t.tapAt(const Offset(5, 5));
    await t.pumpAndSettle();
    expect(result, isFalse);
  });

  testWidgets('SectionHeader menampilkan judul dan meta', (t) async {
    await _pump(t, const SectionHeader(title: 'Hari ini', meta: '2 tugas', dot: Color(0xFFF0A92B)));
    expect(find.text('Hari ini'), findsOneWidget);
    expect(find.text('2 tugas'), findsOneWidget);
  });

  testWidgets('IconTile memakai teks gelap di atas kuning', (t) async {
    await _pump(t, const IconTile(icon: Icons.book, color: Color(0xFFF0A92B)));
    expect(t.widget<Icon>(find.byIcon(Icons.book)).color, const Color(0xFF1C1A33));
  });

  testWidgets('AppCard tap, EmptyState, SkeletonList, AppFab', (t) async {
    var taps = 0;
    var fab = 0;
    await _pump(
      t,
      Stack(
        children: [
          ListView(
            children: [
              AppCard(onTap: () => taps++, child: const Text('kartu')),
              const SizedBox(
                height: 300,
                child: EmptyState(icon: Icons.note, message: 'Belum ada kartu.'),
              ),
              const SizedBox(height: 400, child: SkeletonList(count: 2, hero: true)),
            ],
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: AppFab(tooltip: 'Tambah', onPressed: () => fab++),
          ),
        ],
      ),
    );
    await t.tap(find.text('kartu'));
    expect(taps, 1);
    expect(find.text('Belum ada kartu.'), findsOneWidget);
    await t.tap(find.byTooltip('Tambah'));
    expect(fab, 1);
    expect(kNavClearance, 100);
  });
}
