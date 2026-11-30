import 'package:catatin_app/core/ui/form_scaffold.dart';
import 'package:catatin_app/core/ui/theme/app_theme.dart';
import 'package:catatin_app/core/ui/top_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester t, Widget child) => t.pumpWidget(
  MaterialApp(
    theme: buildTheme(),
    home: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('GreetingHeader dengan nama', (t) async {
    await _pump(t, const GreetingHeader(name: 'Budi Santoso', initials: 'BS'));
    expect(find.text('Halo,'), findsOneWidget);
    expect(find.text('Budi Santoso 👋'), findsOneWidget);
    expect(find.text('BS'), findsOneWidget);
  });

  testWidgets('GreetingHeader nama kosong → Halo 👋', (t) async {
    await _pump(t, const GreetingHeader(name: '', initials: '?'));
    expect(find.text('Halo 👋'), findsOneWidget);
    expect(find.text('Halo,'), findsNothing);
  });

  testWidgets('AppTopBar.back menutup rute yang di-push', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Builder(
          builder: (ctx) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(ctx).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(appBar: AppTopBar.back('Tugas Baru'), body: const SizedBox()),
                ),
              ),
              child: const Text('buka'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('buka'));
    await t.pumpAndSettle();
    expect(find.text('Tugas Baru'), findsOneWidget);
    await t.tap(find.byTooltip('Kembali'));
    await t.pumpAndSettle();
    expect(find.text('Tugas Baru'), findsNothing);
  });

  testWidgets('AppTopBar.title dan TopBarAction', (t) async {
    var n = 0;
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          appBar: AppTopBar.title(
            'Flashcard',
            actions: [TopBarAction(icon: Icons.school, tooltip: 'Belajar', onPressed: () => n++)],
          ),
        ),
      ),
    );
    expect(find.text('Flashcard'), findsOneWidget);
    await t.tap(find.byTooltip('Belajar'));
    expect(n, 1);
  });

  testWidgets('FormScaffold: submit, saving, secondary', (t) async {
    var n = 0;
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: FormScaffold(
          title: 'Ubah Tugas',
          body: const Text('isi'),
          submitLabel: 'Simpan',
          onSubmit: () => n++,
          secondary: const Text('hapus'),
        ),
      ),
    );
    expect(find.text('Ubah Tugas'), findsOneWidget);
    expect(find.text('isi'), findsOneWidget);
    expect(find.text('hapus'), findsOneWidget);
    await t.tap(find.text('Simpan'));
    expect(n, 1);

    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: FormScaffold(
          title: 'Ubah Tugas',
          body: const SizedBox(),
          submitLabel: 'Simpan',
          onSubmit: () => n++,
          saving: true,
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await t.tap(find.text('Simpan'));
    expect(n, 1);
  });
}
