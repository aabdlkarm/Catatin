import 'package:catatin_app/core/l10n/strings.dart';
import 'package:catatin_app/features/notifications/domain/notification_scheduler.dart';
import 'package:catatin_app/features/notifications/domain/reminder_plan.dart';

/// Merekam jadwal yang diminta, tanpa menyentuh plugin perangkat.
class FakeNotificationScheduler implements NotificationScheduler {
  final plans = <List<Reminder>>[];
  int tests = 0;
  int permissionRequests = 0;
  bool grant = true;

  List<Reminder> get last => plans.isEmpty ? const [] : plans.last;

  @override
  Future<void> replaceAll(List<Reminder> reminders, S strings) async => plans.add(reminders);

  @override
  Future<void> cancelAll() async => plans.add(const []);

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grant;
  }

  @override
  Future<void> showTest(S strings) async => tests++;

  @override
  Stream<String> get taps => const Stream.empty();

  @override
  Future<String?> takeLaunchRoute() async => null;
}
