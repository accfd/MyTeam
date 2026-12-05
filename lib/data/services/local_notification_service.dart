import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'team_feed_service.dart';
import 'storage_service.dart';

/// Layanan Notifikasi Lokal OS (Notification Center / System Tray HP)
/// Memantau notifikasi baru dari server dan menampilkannya ke panel notifikasi HP.
class LocalNotificationService {
  LocalNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'myteam_notifications';
  static const String _channelName = 'Notifikasi MyTeam';
  static const String _channelDesc =
      'Notifikasi pengajuan bergabung tim, undangan, dan pembaruan aktivitas.';
  static const String _shownIdsKey = 'shown_os_notification_ids';

  static bool _initialized = false;
  static Timer? _pollTimer;
  static bool _isChecking = false;

  static Future<void> init() async {
    if (_initialized || kIsWeb) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(initSettings);

    if (Platform.isAndroid) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDesc,
          importance: Importance.high,
        ),
      );
      await _requestNotificationPermissionIfNeeded();
    }

    _initialized = true;
  }

  static Future<void> _requestNotificationPermissionIfNeeded() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final status = await Permission.notification.status;
      if (status.isDenied) {
        await Permission.notification.request();
      }
    } catch (e) {
      debugPrint('Gagal meminta izin notifikasi OS: $e');
    }
  }

  /// Memulai polling berkala setiap 20 detik saat aplikasi aktif.
  static void startPolling({VoidCallback? onNewNotification}) {
    if (kIsWeb) return;
    _pollTimer?.cancel();
    checkAndShowNewNotifications(onNewNotification: onNewNotification);
    _pollTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      checkAndShowNewNotifications(onNewNotification: onNewNotification);
    });
  }

  static void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// Mengecek notifikasi belum dibaca dari server dan memunculkan yang baru ke Notification Center HP.
  static Future<void> checkAndShowNewNotifications({
    VoidCallback? onNewNotification,
  }) async {
    if (kIsWeb || _isChecking) return;
    _isChecking = true;
    try {
      if (!_initialized) await init();
      final isLoggedIn = await StorageService.isLoggedIn();
      if (!isLoggedIn) return;

      final notifications = await TeamFeedService.fetchNotifications();
      if (notifications.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      final shownIds =
          (prefs.getStringList(_shownIdsKey) ?? <String>[]).toSet();

      bool hasNew = false;
      for (final notif in notifications) {
        final idNotif = notif['id_notifikasi']?.toString() ?? '';
        if (idNotif.isEmpty || shownIds.contains(idNotif)) continue;

        final readValue = notif['status_dibaca'] ?? notif['dibaca'];
        final isRead = readValue == true || readValue == 1;
        if (isRead) {
          shownIds.add(idNotif);
          continue;
        }

        final type = (notif['tipe'] ?? notif['jenis_notifikasi'])?.toString();
        final namaTim = notif['nama_tim']?.toString();
        final title = notif['judul']?.toString() ?? _titleForType(type, namaTim);
        final body =
            (notif['pesan'] ?? notif['pesan_notifikasi'])?.toString() ??
                'Ada pembaruan baru di MyTeam.';

        await _showSystemNotification(
          id: idNotif.hashCode & 0x7fffffff,
          title: title,
          body: body,
        );
        shownIds.add(idNotif);
        hasNew = true;
      }

      if (shownIds.length > 200) {
        final trimmed = shownIds.toList().sublist(shownIds.length - 200);
        await prefs.setStringList(_shownIdsKey, trimmed);
      } else {
        await prefs.setStringList(_shownIdsKey, shownIds.toList());
      }

      if (hasNew) {
        onNewNotification?.call();
      }
    } catch (e) {
      debugPrint('Gagal sinkronisasi notifikasi OS: $e');
    } finally {
      _isChecking = false;
    }
  }

  static Future<void> _showSystemNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(id, title, body, details);
  }

  static String _titleForType(String? type, String? namaTim) {
    return switch (type) {
      'pengajuan_masuk' =>
        namaTim != null && namaTim.isNotEmpty
            ? 'Lamaran Masuk • $namaTim'
            : 'Pengajuan Bergabung Baru',
      'undangan_tim' || 'undangan_masuk' =>
        namaTim != null && namaTim.isNotEmpty
            ? 'Undangan Tim • $namaTim'
            : 'Undangan Tim',
      'lamaran_diterima' || 'pengajuan_diterima' => 'Pengajuan Diterima',
      'lamaran_ditolak' || 'pengajuan_ditolak' => 'Pengajuan Ditolak',
      'anggota_baru' || 'respon_undangan' => 'Respon Undangan Tim',
      'riwayat_diri_diperbarui' => 'Pembaruan Riwayat Diri',
      _ => 'MyTeam',
    };
  }
}
