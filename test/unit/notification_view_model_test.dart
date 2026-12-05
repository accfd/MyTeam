import 'package:flutter_test/flutter_test.dart';
import 'package:myteam/ui/notifications/view_models/notification_view_model.dart';
import '../../testing/fakes/fake_notification_repository.dart';

void main() {
  group('NotificationViewModel Unit Tests', () {
    test('loadNotifications & markAllRead updates unreadCount', () async {
      final repo = FakeNotificationRepository();
      final vm = NotificationViewModel(notificationRepository: repo);

      await vm.loadNotifications.execute(false);
      expect(vm.loadNotifications.completed, isTrue);
      expect(vm.unreadCount, 1);

      await vm.markAllRead.execute();
      expect(vm.markAllRead.completed, isTrue);
      expect(vm.unreadCount, 0);
    });

    test('loadNotifications exposes error when repository fails', () async {
      final repo = FakeNotificationRepository(shouldFail: true);
      final vm = NotificationViewModel(notificationRepository: repo);

      await vm.loadNotifications.execute(true);
      expect(vm.loadNotifications.error, isTrue);
      expect(vm.loadNotifications.errorMessage, 'Gagal memuat notifikasi.');
    });
  });
}
