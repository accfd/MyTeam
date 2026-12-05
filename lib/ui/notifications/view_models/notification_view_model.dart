import 'package:flutter/foundation.dart';
import '../../../data/model/notification_model.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// ViewModel Pusat Notifikasi lintas modul berbasis Command Pattern.
class NotificationViewModel extends ChangeNotifier {
  NotificationViewModel({required NotificationRepository notificationRepository})
      : _notificationRepository = notificationRepository {
    loadNotifications = Command1<List<NotificationModel>, bool>(_load);
    markAllRead = Command0<void>(_markAllRead);
    markRead = Command1<void, String>(_markRead);
  }

  final NotificationRepository _notificationRepository;

  late final Command1<List<NotificationModel>, bool> loadNotifications;
  late final Command0<void> markAllRead;
  late final Command1<void, String> markRead;

  List<NotificationModel> _notifications = const [];
  List<NotificationModel> get notifications => _notifications;

  int get unreadCount =>
      _notifications.where((n) => !n.statusDibaca).length;

  Future<Result<List<NotificationModel>>> _load(bool forceRefresh) async {
    final result = await _notificationRepository.getNotifications(
      forceRefresh: forceRefresh,
    );
    if (result is Ok<List<NotificationModel>>) {
      _notifications = result.value;
    }
    notifyListeners();
    return result;
  }

  Future<Result<void>> _markAllRead() async {
    final result = await _notificationRepository.markAllRead();
    if (result is Ok<void>) {
      _notifications = _notifications
          .map((n) => n.copyWith(statusDibaca: true))
          .toList();
    }
    notifyListeners();
    return result;
  }

  Future<Result<void>> _markRead(String idNotifikasi) async {
    final result = await _notificationRepository.markRead(idNotifikasi);
    if (result is Ok<void>) {
      _notifications = _notifications
          .map(
            (n) => n.idNotifikasi == idNotifikasi
                ? n.copyWith(statusDibaca: true)
                : n,
          )
          .toList();
    }
    notifyListeners();
    return result;
  }
}
