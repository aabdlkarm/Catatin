import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'l10n/strings.dart';

/// Format tanggal mengikuti bahasa aktif ([S.current]).
String formatDue(DateTime local) => DateFormat('EEE, d MMM HH:mm', S.current.dateLocale).format(local);

String formatMinute(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Waktu ubah catatan relatif terhadap [now] (UI-NOTE-2), aturan berurutan:
/// masa depan / < 1 menit → `Baru saja`; < 60 menit → menit; tanggal sama →
/// jam; tanggal kemarin → `Kemarin`; selain itu `EEE, d MMM`.
String formatEdited(DateTime updatedLocal, DateTime now) {
  final s = S.current;
  final diff = now.difference(updatedLocal);
  if (diff.inMinutes < 1) return s.justNow;
  if (diff.inMinutes < 60) return s.editedMinutes(diff.inMinutes);
  final day = dateOnly(updatedLocal);
  final today = dateOnly(now);
  if (day == today) return s.editedHours(diff.inHours);
  if (day == DateTime(today.year, today.month, today.day - 1)) return s.yesterday;
  return DateFormat('EEE, d MMM', s.dateLocale).format(updatedLocal);
}
