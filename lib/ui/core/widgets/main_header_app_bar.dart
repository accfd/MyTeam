import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/services/fcm_notification_service.dart';
import '../../../data/services/team_feed_service.dart';
import '../../notifications/widgets/notifications_modal.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'clay_widgets.dart';

/// Header Resmi MyTeam Claymorphism untuk layar utama (Talenta, Tim Saya, Status, Profil)
/// - Kiri: Lingkaran clay navy berisi ikon `school` + 'MyTeam' + subjudul halaman
/// - Kanan: Tombol segarkan & tombol notifikasi bulat clay (opsional)
class MainHeaderAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String subtitle;
  final VoidCallback? onRefresh;
  final List<Widget>? extraActions;
  final bool showNotifications;

  const MainHeaderAppBar({
    super.key,
    required this.subtitle,
    this.onRefresh,
    this.extraActions,
    this.showNotifications = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  State<MainHeaderAppBar> createState() => _MainHeaderAppBarState();
}

class _MainHeaderAppBarState extends State<MainHeaderAppBar> {
  int _unreadCount = 0;
  FcmNotificationService? _fcmService;

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        _fcmService = context.read<FcmNotificationService?>();
        _fcmService?.incomingMessageSignal.addListener(_loadUnreadCount);
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _fcmService?.incomingMessageSignal.removeListener(_loadUnreadCount);
    super.dispose();
  }

  Future<void> _loadUnreadCount() async {
    try {
      final count = await TeamFeedService.fetchUnreadNotificationCount();
      if (mounted) setState(() => _unreadCount = count);
    } catch (error) {
      debugPrint('Gagal memuat jumlah notifikasi belum dibaca: $error');
    }
  }

  Future<void> _showNotifications() async {
    await NotificationsModal.show(context);
    await _loadUnreadCount();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Row(
            children: [
              // Lingkaran Navy Clay dengan ikon school
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryButtonGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.34),
                      blurRadius: 16,
                      spreadRadius: -4,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.school_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'MyTeam',
                      style: AppTextStyles.titleMd.copyWith(
                        height: 1.2,
                      ),
                    ),
                    Text(
                      widget.subtitle,
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (widget.extraActions != null) ...widget.extraActions!,
              if (widget.onRefresh != null) ...[
                const SizedBox(width: 8),
                ClayIconButton(
                  icon: Icons.refresh_rounded,
                  onPressed: widget.onRefresh,
                  tooltip: 'Segarkan Halaman',
                ),
              ],
              if (widget.showNotifications) ...[
                const SizedBox(width: 8),
                ClayIconButton(
                  icon: Icons.notifications_outlined,
                  onPressed: _showNotifications,
                  tooltip: 'Notifikasi',
                  badgeCount: _unreadCount,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
