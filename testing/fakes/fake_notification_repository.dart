import 'package:myteam/data/model/notification_model.dart';
import 'package:myteam/data/repositories/notification_repository.dart';
import 'package:myteam/utils/result.dart';

/// Fake NotificationRepository untuk pengujian Unit & Widget tanpa jaringan.
class FakeNotificationRepository implements NotificationRepository {
  FakeNotificationRepository({this.shouldFail = false});

  bool shouldFail;
  final List<NotificationModel> _items = [
    const NotificationModel(
      idNotifikasi: 'notif_01',
      jenisNotifikasi: 'pengajuan_masuk',
      pesanNotifikasi: 'Budi melamar posisi UI/UX pada tim Garuda AI.',
      waktuNotifikasi: '2026-12-01 10:00',
      statusDibaca: false,
      idTim: 'tim_01',
      namaTim: 'Garuda AI',
    ),
    const NotificationModel(
      idNotifikasi: 'notif_02',
      jenisNotifikasi: 'pengajuan_diterima',
      pesanNotifikasi: 'Lamaran Anda pada tim Andalas Robotics diterima.',
      waktuNotifikasi: '2026-12-01 09:00',
      statusDibaca: true,
    ),
  ];

  @override
  Future<Result<List<NotificationModel>>> getNotifications({
    bool forceRefresh = false,
  }) async {
    if (shouldFail) {
      return Result.error(Exception('Gagal memuat notifikasi.'));
    }
    return Result.ok(List<NotificationModel>.from(_items));
  }

  @override
  Future<Result<int>> getUnreadCount() async {
    if (shouldFail) return Result.error(Exception('Gagal hitung notifikasi.'));
    return Result.ok(_items.where((n) => !n.statusDibaca).length);
  }

  @override
  Future<Result<void>> markAllRead() async {
    if (shouldFail) return Result.error(Exception('Gagal menandai dibaca.'));
    for (int i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(statusDibaca: true);
    }
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> markRead(String idNotifikasi) async {
    if (shouldFail) return Result.error(Exception('Gagal menandai dibaca.'));
    for (int i = 0; i < _items.length; i++) {
      if (_items[i].idNotifikasi == idNotifikasi) {
        _items[i] = _items[i].copyWith(statusDibaca: true);
      }
    }
    return const Result.ok(null);
  }

  @override
  void invalidateCache() {}
}
