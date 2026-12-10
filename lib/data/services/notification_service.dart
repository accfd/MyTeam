import '../../config/api_endpoints.dart';
import '../../utils/result.dart';
import '../model/notification_model.dart';
import 'api_client.dart';

/// Stateless service untuk endpoint notifikasi (`/notifications`).
class NotificationService {
  const NotificationService(this._apiClient);

  final DataApiClient _apiClient;

  Future<Result<List<NotificationModel>>> fetchNotifications() async {
    final result = await _apiClient.get(ApiEndpoints.notifications);
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    final list = (result.asOk.value['data'] as List<dynamic>? ?? [])
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return Result.ok(list);
  }

  Future<Result<int>> fetchUnreadCount() async {
    final result = await _apiClient.get(ApiEndpoints.unreadCount);
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    final count = result.asOk.value['data']?['unread_count'];
    if (count is num) return Result.ok(count.toInt());
    return Result.error(
      Exception('Jumlah notifikasi belum dibaca tidak valid.'),
    );
  }

  Future<Result<void>> markAllRead() async {
    final result = await _apiClient.patch(ApiEndpoints.readAllNotifications);
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    return const Result.ok(null);
  }

  Future<Result<void>> markRead(String idNotifikasi) async {
    final result = await _apiClient.patch(
      ApiEndpoints.markNotificationRead(idNotifikasi),
    );
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    return const Result.ok(null);
  }

  Future<Result<void>> registerDevice({
    required String fid,
    String platform = 'android',
  }) async {
    final result = await _apiClient.post(
      ApiEndpoints.registerDevice,
      body: {
        'fid': fid,
        'platform': platform,
      },
    );
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    return const Result.ok(null);
  }

  Future<Result<void>> unregisterDevice({required String fid}) async {
    final result = await _apiClient.post(
      ApiEndpoints.unregisterDevice,
      body: {'fid': fid},
    );
    if (result is Error<Map<String, dynamic>>) {
      return Result.error(result.error);
    }
    return const Result.ok(null);
  }
}
