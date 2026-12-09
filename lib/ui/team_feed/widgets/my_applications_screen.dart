import 'package:flutter/material.dart';
import '../../../data/model/my_application_model.dart';
import '../../../data/services/team_feed_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import 'team_feed_detail_screen.dart';

/// Layar Status Pengajuan Saya (FR-20) — MyTeam Claymorphism
class MyApplicationsScreen extends StatefulWidget {
  final String? initialFilter;

  const MyApplicationsScreen({
    super.key,
    this.initialFilter,
  });

  @override
  State<MyApplicationsScreen> createState() => _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends State<MyApplicationsScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  MyApplicationsResult? _result;

  late String _selectedFilter;
  final List<String> _filters = ['Semua', 'Menunggu', 'Diterima', 'Ditolak'];

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.initialFilter ?? 'Semua';
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await TeamFeedService.getMyApplications(
        status: _selectedFilter == 'Semua' ? null : _selectedFilter,
      );
      if (mounted) {
        setState(() {
          _result = res;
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

  @override
  Widget build(BuildContext context) {
    final summary = _result?.summary ?? const MyApplicationsSummary();
    final apps = _result?.applications ?? [];

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ClayBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ClaySubPageHeader(
                title: 'Pengajuan Saya',
                actions: [
                  ClayIconButton(
                    icon: Icons.refresh_rounded,
                    onPressed: _loadApplications,
                  ),
                ],
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadApplications,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                    children: [
                      Row(
                        children: [
                          _stat('${summary.total}', 'Total', AppColors.onSurface),
                          const SizedBox(width: 8),
                          _stat(
                            '${summary.menunggu}',
                            'Menunggu',
                            AppColors.onSecondaryContainer,
                          ),
                          const SizedBox(width: 8),
                          _stat('${summary.diterima}', 'Diterima', AppColors.primary),
                          const SizedBox(width: 8),
                          _stat(
                            '${summary.ditolak}',
                            'Ditolak',
                            AppColors.statusDangerText,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 44,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _filters.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, idx) {
                            final f = _filters[idx];
                            final selected = _selectedFilter == f;
                            return GestureDetector(
                              onTap: () {
                                if (_selectedFilter == f) return;
                                setState(() => _selectedFilter = f);
                                _loadApplications();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  gradient: selected
                                      ? AppColors.primaryButtonGradient
                                      : AppColors.cardGradient,
                                  borderRadius: BorderRadius.circular(999),
                                  border: selected
                                      ? null
                                      : Border.all(
                                          color:
                                              Colors.white.withValues(alpha: 0.9),
                                          width: 1.5,
                                        ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  f,
                                  style: AppTextStyles.labelMd.copyWith(
                                    color: selected
                                        ? Colors.white
                                        : AppColors.onSurface,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.only(top: 40),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      else if (_errorMessage != null)
                        ClayCard(
                          borderRadius: 28,
                          child: Column(
                            children: [
                              Text(_errorMessage!, style: AppTextStyles.bodyMd),
                              const SizedBox(height: 12),
                              ClayButton(
                                label: 'Coba Lagi',
                                onPressed: _loadApplications,
                              ),
                            ],
                          ),
                        )
                      else if (apps.isEmpty)
                        ClayCard(
                          borderRadius: 28,
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              const Clay3DBadgeIcon(
                                icon: Icons.assignment_outlined,
                                size: 60,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Belum Ada Pengajuan',
                                style: AppTextStyles.headlineMd,
                              ),
                            ],
                          ),
                        )
                      else
                        ...apps.map(
                          (app) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _buildAppCard(app),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String val, String label, Color color) {
    return Expanded(
      child: ClayCard(
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: Column(
          children: [
            Text(val, style: AppTextStyles.headlineMd.copyWith(color: color)),
            Text(
              label,
              style: AppTextStyles.labelSm.copyWith(
                color: label == 'Total' ? AppColors.onSurfaceVariant : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppCard(MyApplicationModel app) {
    final Color bg;
    final Color fg;
    final IconData icon;
    final String label;
    if (app.isDiterima) {
      bg = AppColors.primary;
      fg = Colors.white;
      icon = Icons.check_rounded;
      label = 'Diterima';
    } else if (app.isDitolak) {
      bg = AppColors.error;
      fg = AppColors.onError;
      icon = Icons.close_rounded;
      label = 'Ditolak';
    } else {
      bg = AppColors.secondary;
      fg = AppColors.onSecondary;
      icon = Icons.schedule_rounded;
      label = 'Menunggu';
    }

    return ClayCard(
      borderRadius: 28,
      padding: const EdgeInsets.all(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TeamFeedDetailScreen(
              idTim: app.idTim,
              namaTim: app.namaTim,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.namaTim, style: AppTextStyles.titleMd),
                    Text(
                      app.namaKegiatan,
                      style: AppTextStyles.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              ClayChip(
                icon: icon,
                label: label,
                backgroundColor: bg,
                textColor: fg,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.outlineVariant),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.work_outline_rounded,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  app.posisi,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                app.relativeTime,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
