import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

String formatDue(DateTime local) => DateFormat('EEE, d MMM HH:mm', 'id_ID').format(local);

String formatMinute(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Waktu ubah catatan relatif terhadap [now] (UI-NOTE-2), aturan berurutan:
/// masa depan / < 1 menit → `Baru saja`; < 60 menit → menit; tanggal sama →
/// jam; tanggal kemarin → `Kemarin`; selain itu `EEE, d MMM`.
String formatEdited(DateTime updatedLocal, DateTime now) {
  final diff = now.difference(updatedLocal);
  if (diff.inMinutes < 1) return 'Baru saja';
  if (diff.inMinutes < 60) return 'Diubah ${diff.inMinutes} menit lalu';
  final day = dateOnly(updatedLocal);
  final today = dateOnly(now);
  if (day == today) return 'Diubah ${diff.inHours} jam lalu';
  if (day == DateTime(today.year, today.month, today.day - 1)) return 'Kemarin';
  return DateFormat('EEE, d MMM', 'id_ID').format(updatedLocal);
}
