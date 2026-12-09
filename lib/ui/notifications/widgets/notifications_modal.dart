import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../data/services/fcm_notification_service.dart';
import '../../../data/services/team_feed_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../team_feed/widgets/team_applications_screen.dart';

/// Modal Pusat Notifikasi — mengikuti desain Stitch ("MyTeam — Notifikasi")
class NotificationsModal extends StatefulWidget {
  const NotificationsModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NotificationsModal(),
    );
  }

  @override
  State<NotificationsModal> createState() => _NotificationsModalState();
}

class _NotificationsModalState extends State<NotificationsModal> {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await TeamFeedService.fetchNotifications();
      if (mounted) {
        setState(() {
          _notifications = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await TeamFeedService.markAllNotificationsRead();
      await _loadNotifications();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menandai notifikasi dibaca: $error')),
      );
    }
  }

  Future<void> _onTapNotification(
    Map<String, dynamic> notif,
    bool isRead,
  ) async {
    final idNotif = notif['id_notifikasi']?.toString();
    if (!isRead && idNotif != null && idNotif.isNotEmpty) {
      setState(() => notif['status_dibaca'] = true);
      try {
        await TeamFeedService.markNotificationRead(idNotif);
      } catch (_) {}
    }

    final type = (notif['tipe'] ?? notif['jenis_notifikasi'])?.toString();
    final idTim = notif['id_tim']?.toString();
    final namaTim = notif['nama_tim']?.toString();

    if (type == 'pengajuan_masuk' &&
        idTim != null &&
        idTim.isNotEmpty &&
        mounted) {
      final navigator = Navigator.of(context);
      navigator.pop();
      navigator.push(
        MaterialPageRoute(
          builder: (_) => TeamApplicationsScreen(
            idTim: idTim,
            teamName: namaTim,
          ),
        ),
      );
    }
  }

  bool _isToday(String? raw) {
    if (raw == null || raw.isEmpty) return true;
    try {
      final dt = DateTime.parse(raw).toLocal();
      final now = DateTime.now();
      return dt.year == now.year && dt.month == now.month && dt.day == now.day;
    } catch (_) {
      return true;
    }
  }

  String _relativeTime(String? raw) {
    if (raw == null || raw.isEmpty) return 'Baru saja';
    try {
      final dt = DateTime.parse(raw).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inSeconds < 60) return 'Baru saja';
      if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
      if (diff.inHours < 24) return '${diff.inHours} jam lalu';
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  (IconData, Color, Color) _styleForType(String? type) {
    return switch (type) {
      'lamaran_diterima' || 'pengajuan_diterima' => (
          Icons.check_circle_rounded,
          AppColors.primaryContainer,
          AppColors.onPrimaryContainer,
        ),
      'pengajuan_masuk' || 'anggota_baru' || 'respon_undangan' => (
          Icons.person_add_rounded,
          AppColors.tertiaryContainer,
          AppColors.onTertiaryContainer,
        ),
      'undangan_tim' || 'undangan_masuk' => (
          Icons.mail_rounded,
          AppColors.tertiaryContainer,
          AppColors.onTertiaryContainer,
        ),
      'lamaran_ditolak' || 'pengajuan_ditolak' => (
          Icons.cancel_rounded,
          AppColors.error,
          AppColors.onError,
        ),
      'riwayat_diri_diperbarui' => (
          Icons.person_rounded,
          AppColors.secondaryContainer,
          AppColors.onSecondaryContainer,
        ),
      _ => (
          Icons.notifications_rounded,
          AppColors.primaryContainer,
          AppColors.onPrimaryContainer,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) {
      final isRead = n['status_dibaca'] ?? n['dibaca'];
      return isRead == false || isRead == 0;
    }).length;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: ClayBottomSheetContainer(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header (Stitch: Back/Close + "Notifikasi" + "Tandai semua dibaca")
            Row(
              children: [
                ClayIconButton(
                  icon: Icons.close_rounded,
                  size: 40,
                  iconSize: 20,
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Notifikasi', style: AppTextStyles.headlineMd),
                ),
                if (unreadCount > 0)
                  GestureDetector(
                    onTap: _markAllAsRead,
                    child: Text(
                      'Tandai semua dibaca',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            Flexible(child: _buildBody()),
            _buildCompactFcmTokenBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: ClayCard(
          borderRadius: 28,
          child: Column(
            children: [
              const Clay3DBadgeIcon(
                icon: Icons.error_outline_rounded,
                isDanger: true,
                size: 56,
              ),
              const SizedBox(height: 12),
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              ClayButton(label: 'Coba Lagi', onPressed: _loadNotifications),
            ],
          ),
        ),
      );
    }

    if (_notifications.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: ClayCard(
          borderRadius: 28,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Clay3DBadgeIcon(
                icon: Icons.notifications_none_rounded,
                size: 64,
              ),
              const SizedBox(height: 14),
              Text('Belum Ada Notifikasi', style: AppTextStyles.headlineMd),
              const SizedBox(height: 6),
              Text(
                'Semua pembaruan pengajuan, undangan, dan aktivitas tim akan tampil di sini.',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final todayList = <Map<String, dynamic>>[];
    final olderList = <Map<String, dynamic>>[];
    for (final n in _notifications) {
      final rawDate = (n['created_at'] ?? n['waktu_notifikasi'])?.toString();
      if (_isToday(rawDate)) {
        todayList.add(n);
      } else {
        olderList.add(n);
      }
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadNotifications,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (todayList.isNotEmpty) ...[
              Text('Hari Ini', style: AppTextStyles.titleMd),
              const SizedBox(height: 10),
              ...todayList.map(_buildNotifCard),
              const SizedBox(height: 14),
            ],
            if (olderList.isNotEmpty) ...[
              Text('Sebelumnya', style: AppTextStyles.titleMd),
              const SizedBox(height: 10),
              ...olderList.map(_buildNotifCard),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotifCard(Map<String, dynamic> notif) {
    final type = (notif['tipe'] ?? notif['jenis_notifikasi'])?.toString();
    final pesan = (notif['pesan'] ?? notif['judul'] ?? 'Pembaruan baru')
        .toString();
    final rawTime =
        (notif['created_at'] ?? notif['waktu_notifikasi'])?.toString();
    final readVal = notif['status_dibaca'] ?? notif['dibaca'];
    final isRead = readVal == true || readVal == 1;
    final style = _styleForType(type);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClayCard(
        borderRadius: 28,
        padding: const EdgeInsets.all(16),
        onTap: () => _onTapNotification(notif, isRead),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: style.$2,
                shape: BoxShape.circle,
              ),
              child: Icon(style.$1, color: style.$3, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pesan,
                    style: AppTextStyles.bodyMd,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _relativeTime(rawTime),
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (!isRead) ...[
              const SizedBox(width: 8),
              Container(
                margin: const EdgeInsets.only(top: 6),
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompactFcmTokenBar(BuildContext context) {
    FcmNotificationService? fcmService;
    try {
      fcmService = context.read<FcmNotificationService?>();
    } catch (_) {
      fcmService = null;
    }
    if (fcmService == null) return const SizedBox.shrink();

    return ValueListenableBuilder<String?>(
      valueListenable: fcmService.installationId,
      builder: (context, fid, _) {
        if (fid == null || fid.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: fid));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('FCM Installation ID disalin.')),
              );
            },
            child: ClayInsetBox(
              borderRadius: 16,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.key_rounded,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'FID: $fid',
                      style: AppTextStyles.labelSm,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(
                    Icons.copy_rounded,
                    size: 14,
                    color: AppColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
