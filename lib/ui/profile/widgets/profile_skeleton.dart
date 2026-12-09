import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/clay_widgets.dart';

/// Komponen Skeleton Box dengan palet Claymorphism
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxShape shape;

  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.outlineVariant,
        borderRadius: shape == BoxShape.circle
            ? null
            : (borderRadius ?? BorderRadius.circular(12)),
        shape: shape,
      ),
    );
  }
}

/// Skeleton Screen untuk Layar Profil Mahasiswa — MyTeam Claymorphism
class ProfileSkeleton extends StatefulWidget {
  const ProfileSkeleton({super.key});

  @override
  State<ProfileSkeleton> createState() => _ProfileSkeletonState();
}

class _ProfileSkeletonState extends State<ProfileSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.45, end: 0.9).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _pulseAnimation,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
        children: [
          // 1. Hero Card Skeleton
          ClayCard(
            padding: const EdgeInsets.all(16),
            borderRadius: 28,
            child: Row(
              children: const [
                SkeletonBox(width: 64, height: 64, shape: BoxShape.circle),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 150, height: 18),
                      SizedBox(height: 8),
                      SkeletonBox(width: 110, height: 13),
                      SizedBox(height: 8),
                      SkeletonBox(width: 96, height: 22),
                    ],
                  ),
                ),
                SkeletonBox(width: 40, height: 40, shape: BoxShape.circle),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Segmented Bar Skeleton
          ClayInsetBox(
            borderRadius: 9999,
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(
                  width: 110,
                  height: 36,
                  borderRadius: BorderRadius.circular(9999),
                ),
                const SkeletonBox(width: 36, height: 36, shape: BoxShape.circle),
                const SkeletonBox(width: 36, height: 36, shape: BoxShape.circle),
                const SkeletonBox(width: 36, height: 36, shape: BoxShape.circle),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Tentang Saya Skeleton
          const ClayCard(
            padding: EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 120, height: 16),
                SizedBox(height: 12),
                SkeletonBox(width: double.infinity, height: 13),
                SizedBox(height: 8),
                SkeletonBox(width: double.infinity, height: 13),
                SizedBox(height: 8),
                SkeletonBox(width: 210, height: 13),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4. Akademik Skeleton
          ClayCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 100, height: 16),
                const SizedBox(height: 12),
                ...List.generate(
                  3,
                  (_) => const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: ClayInsetBox(
                      borderRadius: 20,
                      padding: EdgeInsets.all(12),
                      child: Row(
                        children: [
                          SkeletonBox(
                            width: 36,
                            height: 36,
                            shape: BoxShape.circle,
                          ),
                          SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SkeletonBox(width: 90, height: 11),
                              SizedBox(height: 6),
                              SkeletonBox(width: 150, height: 15),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
