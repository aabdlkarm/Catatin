import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Transisi ringan saat tema (mode terang/gelap atau aksen) diganti.
///
/// Bawaan `MaterialApp` menganimasikan tema dengan `ThemeData.lerp` di setiap
/// frame selama transisi. Akibatnya seluruh pohon widget yang memakai tema
/// (semua tab di `StatefulShellRoute`, termasuk yang tersembunyi, plus lembar
/// yang sedang terbuka) dibangun ulang sekitar 12 kali, dan gaya status bar
/// dikirim ke Android di setiap frame. Itu yang membuat animasinya terasa berat.
///
/// Di sini animasi tema bawaan dimatikan (`themeAnimationDuration: Duration.zero`).
/// Sebagai gantinya, tampilan lama dipotret sekali (`toImageSync`, tetap di GPU),
/// tema baru diterapkan dalam satu build, lalu potret lama dipudarkan di atasnya.
/// Per frame hanya ada satu lapisan gambar yang berubah opasitasnya.
class ThemeFade extends StatefulWidget {
  const ThemeFade({super.key, required this.child});

  final Widget child;

  static const duration = Duration(milliseconds: 280);

  /// Jalankan [change] (yang mengganti tema) dengan transisi pudar.
  /// Tanpa [ThemeFade] di atas [context], [change] langsung dijalankan.
  static Future<void> run(BuildContext context, Future<void> Function() change) {
    final state = context.findAncestorStateOfType<_ThemeFadeState>();
    return state == null ? change() : state._run(change);
  }

  @override
  State<ThemeFade> createState() => _ThemeFadeState();
}

class _ThemeFadeState extends State<ThemeFade> with SingleTickerProviderStateMixin {
  final _boundary = GlobalKey();
  late final AnimationController _fade = AnimationController(vsync: this, duration: ThemeFade.duration)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _clear();
    });
  late final Animation<double> _opacity = Tween<double>(
    begin: 1,
    end: 0,
  ).animate(CurvedAnimation(parent: _fade, curve: Curves.easeOutCubic));
  ui.Image? _snapshot;

  Future<void> _run(Future<void> Function() change) async {
    // Pudar sedang berjalan: biarkan potret lama terus memudar ke tema terbaru.
    if (_fade.isAnimating || MediaQuery.disableAnimationsOf(context)) return change();
    // Pastikan frame terakhir selesai dilukis agar potretnya utuh.
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) _capture();
    return change();
  }

  void _capture() {
    final boundary = _boundary.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary || !boundary.hasSize) return;
    final ui.Image image;
    try {
      image = boundary.toImageSync(pixelRatio: View.of(context).devicePixelRatio);
    } on Object {
      // Gagal memotret (mis. lapisan belum siap): ganti tema tanpa transisi.
      return;
    }
    _snapshot?.dispose();
    setState(() => _snapshot = image);
    _fade.forward(from: 0);
  }

  void _clear() {
    final image = _snapshot;
    if (image == null) return;
    if (mounted) setState(() => _snapshot = null);
    image.dispose();
  }

  @override
  void dispose() {
    _fade.dispose();
    _snapshot?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return Stack(
      fit: StackFit.expand,
      alignment: Alignment.topLeft,
      children: [
        RepaintBoundary(key: _boundary, child: widget.child),
        if (snapshot != null)
          IgnorePointer(
            child: FadeTransition(
              opacity: _opacity,
              child: RawImage(image: snapshot, fit: BoxFit.fill),
            ),
          ),
      ],
    );
  }
}
