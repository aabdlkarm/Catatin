import 'package:catatin_app/core/riverpod.dart';
import 'package:catatin_app/features/auth/domain/auth_repository.dart';
import 'package:catatin_app/features/tasks/domain/task_repository.dart';
import 'package:catatin_app/features/tasks/ui/tasks_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_auth_repository.dart';
import '../fakes/fake_task_repository.dart';

void main() {
  test('ganti akun memuat ulang data (tidak memakai cache akun lama)', () async {
    final auth = FakeAuthRepository(
      initial: const AppUser(id: 'A', email: 'a@x'),
    );
    final tasks = FakeTaskRepository([task('milikA')]);
    final c = ProviderContainer(
      retry: noRetry,
      overrides: [authRepositoryProvider.overrideWithValue(auth), taskRepositoryProvider.overrideWithValue(tasks)],
    );
    addTearDown(c.dispose);
    final sub = c.listen(tasksControllerProvider, (_, _) {});
    addTearDown(sub.close);
    await c.read(tasksControllerProvider.future);
    expect(tasks.fetchCalls, 1);

    tasks.items.clear();
    await auth.signOut();
    auth.emit(const AppUser(id: 'B', email: 'b@x'));
    await Future<void>.delayed(Duration.zero);
    final list = await c.read(tasksControllerProvider.future);
    expect(tasks.fetchCalls, greaterThan(1));
    expect(list, isEmpty);
  });
}
