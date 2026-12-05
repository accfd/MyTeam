import '../../utils/result.dart';
import '../model/notification_model.dart';
import '../services/notification_service.dart';

/// Kontrak Repository Notifikasi (SSOT inbox notifikasi lintas modul).
abstract interface class NotificationRepository {
  Future<Result<List<NotificationModel>>> getNotifications({
    bool forceRefresh = false,
  });

  Future<Result<int>> getUnreadCount();

  Future<Result<void>> markAllRead();

  Future<Result<void>> markRead(String idNotifikasi);

  void invalidateCache();
}

/// Implementasi Remote + In-Memory Cache untuk NotificationRepository.
class NotificationRepositoryRemote implements NotificationRepository {
  NotificationRepositoryRemote({
    required NotificationService notificationService,
  }) : _notificationService = notificationService;

  final NotificationService _notificationService;
  List<NotificationModel>? _cachedNotifications;

  @override
  Future<Result<List<NotificationModel>>> getNotifications({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedNotifications != null) {
      return Result.ok(List.unmodifiable(_cachedNotifications!));
    }
    final result = await _notificationService.fetchNotifications();
    if (result is Ok<List<NotificationModel>>) {
      _cachedNotifications = result.value;
    }
    return result;
  }

  @override
  Future<Result<int>> getUnreadCount() =>
      _notificationService.fetchUnreadCount();

  @override
  Future<Result<void>> markAllRead() async {
    final result = await _notificationService.markAllRead();
    if (result is Ok<void> && _cachedNotifications != null) {
      _cachedNotifications = _cachedNotifications!
          .map((n) => n.copyWith(statusDibaca: true))
          .toList();
    }
    return result;
  }

  @override
  Future<Result<void>> markRead(String idNotifikasi) async {
    final result = await _notificationService.markRead(idNotifikasi);
    if (result is Ok<void> && _cachedNotifications != null) {
      _cachedNotifications = _cachedNotifications!
          .map(
            (n) => n.idNotifikasi == idNotifikasi
                ? n.copyWith(statusDibaca: true)
                : n,
          )
          .toList();
    }
    return result;
  }

  @override
  void invalidateCache() {
    _cachedNotifications = null;
  }
}
