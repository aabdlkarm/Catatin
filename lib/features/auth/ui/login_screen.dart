import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../domain/auth_repository.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _loading = false;

  Future<void> _signIn() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      // Aplikasi berjalan lokal: "Mulai" langsung membuat sesi di perangkat.
      await ref.read(authRepositoryProvider).signIn();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal masuk. Coba lagi.')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _Hero(),
                  const SizedBox(height: 32),
                  // Wordmark: "Catat" + "in" berwarna primer (catat-in).
                  Text.rich(
                    TextSpan(
                      text: 'Catat',
                      children: [
                        TextSpan(
                          text: 'in',
                          style: TextStyle(color: cc.primary),
                        ),
                      ],
                    ),
                    style: text.headlineSmall!.copyWith(fontSize: 32, height: 40 / 32, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Catat tugas, jadwal kuliah, flashcard, dan catatan di satu tempat.',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium!.copyWith(color: cc.textSecondary),
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    key: const ValueKey('start-button'),
                    label: _loading ? 'Memproses…' : 'Mulai',
                    loading: _loading,
                    onPressed: _signIn,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tanpa akun. Semua data tersimpan di perangkat ini.',
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Blok hero M01: gradien, logo Catatin (kartu bertumpuk), dan tiga stiker dekoratif.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final glow = cc.onPrimary.withValues(alpha: 0.12);
    // 360 sesuai Figma di layar 800dp; mengecil di layar pendek agar tombol tetap terlihat.
    final height = (MediaQuery.sizeOf(context).height * 0.45).clamp(240.0, 360.0);
    return ExcludeSemantics(
      child: Container(
        height: height,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: cc.primaryGradient,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [cc.floatingShadow],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(color: glow, shape: BoxShape.circle),
              ),
            ),
            Positioned(
              bottom: -70,
              left: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(color: glow, shape: BoxShape.circle),
              ),
            ),
            Center(
              child: DecoratedBox(
                // Radius bayangan = rx 28/120 dari SVG pada ukuran 104.
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(104 * 28 / 120),
                  boxShadow: [cc.floatingShadow],
                ),
                child: SvgPicture.asset(
                  'assets/brand/catatin_logo.svg',
                  key: const ValueKey('app-logo'),
                  width: 104,
                  height: 104,
                ),
              ),
            ),
            const Positioned(top: 36, left: 20, child: _Sticker(label: 'Kuis Bab 3 · 13:00', degrees: -7)),
            Positioned(
              top: height * 0.25,
              right: 16,
              child: const _Sticker(label: 'Kalkulus 08:00', degrees: 6),
            ),
            const Positioned(bottom: 44, left: 40, child: _Sticker(label: '5 kartu', degrees: -6)),
          ],
        ),
      ),
    );
  }
}

class _Sticker extends StatelessWidget {
  const _Sticker({required this.label, required this.degrees});

  final String label;
  final double degrees;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: degrees * math.pi / 180,
      child: AppCard(
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(label, style: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 12)),
      ),
    );
  }
}
