import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/clay_widgets.dart';
import '../../../data/model/platform_upload_file.dart';

/// Layar Atur & Potong Foto Profil (gaya WhatsApp/Instagram, Pure Flutter)
/// Mendukung pan/geser, pinch-to-zoom, putar 90°, dan reset dalam bingkai lingkaran 1:1.
class ProfilePhotoCropScreen extends StatefulWidget {
  final PlatformUploadFile sourceFile;

  const ProfilePhotoCropScreen({
    super.key,
    required this.sourceFile,
  });

  @override
  State<ProfilePhotoCropScreen> createState() => _ProfilePhotoCropScreenState();
}

class _ProfilePhotoCropScreenState extends State<ProfilePhotoCropScreen> {
  final GlobalKey _cropBoundaryKey = GlobalKey();
  final TransformationController _transformCtrl = TransformationController();
  late final Uint8List _sourceBytes =
      Uint8List.fromList(widget.sourceFile.bytes);

  double? _imageWidth;
  double? _imageHeight;
  int _quarterTurns = 0;
  bool _isExporting = false;
  double? _lastViewportSize;

  @override
  void initState() {
    super.initState();
    _decodeImageDimensions();
  }

  @override
  void dispose() {
    _transformCtrl.dispose();
    super.dispose();
  }

  Future<void> _decodeImageDimensions() async {
    try {
      final decoded = await decodeImageFromList(_sourceBytes);
      if (!mounted) {
        decoded.dispose();
        return;
      }
      setState(() {
        _imageWidth = decoded.width.toDouble();
        _imageHeight = decoded.height.toDouble();
      });
      decoded.dispose();
      if (_lastViewportSize != null) {
        _centerImage(_lastViewportSize!);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _imageWidth = 1000;
        _imageHeight = 1000;
      });
    }
  }

  Size _computeChildSize(double viewportSize) {
    final rawW = _imageWidth ?? viewportSize;
    final rawH = _imageHeight ?? viewportSize;
    final isOddTurn = _quarterTurns.isOdd;
    final displayW = isOddTurn ? rawH : rawW;
    final displayH = isOddTurn ? rawW : rawH;
    final baseScale = math.max(viewportSize / displayW, viewportSize / displayH);
    return Size(displayW * baseScale, displayH * baseScale);
  }

  void _centerImage(double viewportSize) {
    final childSize = _computeChildSize(viewportSize);
    final dx = -(childSize.width - viewportSize) / 2;
    final dy = -(childSize.height - viewportSize) / 2;
    _transformCtrl.value = Matrix4.translationValues(dx, dy, 0);
  }

  void _rotateRight(double viewportSize) {
    setState(() {
      _quarterTurns = (_quarterTurns + 1) % 4;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _centerImage(viewportSize);
    });
  }

  void _resetTransform(double viewportSize) {
    setState(() {
      _quarterTurns = 0;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _centerImage(viewportSize);
    });
  }

  Future<void> _confirmCrop(double viewportSize) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final boundary = _cropBoundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('Area pratinjau foto belum siap.');
      }

      // Target resolusi output sekitar 640x640 px agar tajam namun tetap ringan (< 500 KB)
      final pixelRatio = (640 / viewportSize).clamp(1.5, 3.0);
      final ui.Image captured = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData =
          await captured.toByteData(format: ui.ImageByteFormat.png);
      captured.dispose();

      if (byteData == null) {
        throw Exception('Gagal memproses hasil potongan foto.');
      }

      final croppedBytes = byteData.buffer.asUint8List();
      final result = PlatformUploadFile(
        name: 'avatar_${DateTime.now().millisecondsSinceEpoch}.png',
        bytes: croppedBytes,
        jenis: 'foto_profil',
      );

      if (!mounted) return;
      Navigator.of(context).pop(result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memotong foto: $e'),
          backgroundColor: AppColors.statusDangerText,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final viewportSize = math.min(screenWidth - 48, 340.0);

    if (_imageWidth != null && _lastViewportSize != viewportSize) {
      _lastViewportSize = viewportSize;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _centerImage(viewportSize);
      });
    }

    final childSize = _computeChildSize(viewportSize);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: ClayBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  children: [
                    // Header
                    ClaySubPageHeader(
                      title: 'Atur Foto Profil',
                      onBack: _isExporting
                          ? () {}
                          : () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: 16),

                    // Crop area
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClayCard(
                              borderRadius: 28,
                              padding: const EdgeInsets.all(10),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: SizedBox(
                                  width: viewportSize,
                                  height: viewportSize,
                                  child: _imageWidth == null
                                      ? const Center(
                                          child: CircularProgressIndicator(
                                            color: AppColors.primary,
                                          ),
                                        )
                                      : Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            // Layer yang di-capture menjadi hasil foto 1:1
                                            RepaintBoundary(
                                              key: _cropBoundaryKey,
                                              child: Container(
                                                color: Colors.black,
                                                child: InteractiveViewer(
                                                  transformationController:
                                                      _transformCtrl,
                                                  constrained: false,
                                                  minScale: 1.0,
                                                  maxScale: 4.0,
                                                  boundaryMargin:
                                                      EdgeInsets.zero,
                                                  child: SizedBox(
                                                    width: childSize.width,
                                                    height: childSize.height,
                                                    child: RotatedBox(
                                                      quarterTurns:
                                                          _quarterTurns,
                                                      child: Image.memory(
                                                        _sourceBytes,
                                                        fit: BoxFit.fill,
                                                        gaplessPlayback: true,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),

                                            // Overlay panduan lingkaran (tidak ikut ter-capture)
                                            IgnorePointer(
                                              child: CustomPaint(
                                                painter: _CircleCropOverlayPainter(),
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Geser untuk atur posisi & cubit untuk perbesar',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodySm.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Toolbar Putar & Reset
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _CropToolButton(
                                  icon: Icons.rotate_right_rounded,
                                  label: 'Putar 90°',
                                  onTap: _isExporting
                                      ? null
                                      : () => _rotateRight(viewportSize),
                                ),
                                const SizedBox(width: 12),
                                _CropToolButton(
                                  icon: Icons.refresh_rounded,
                                  label: 'Reset',
                                  onTap: _isExporting
                                      ? null
                                      : () => _resetTransform(viewportSize),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: ClayButton(
                            label: 'Batal',
                            variant: ClayButtonVariant.secondary,
                            onPressed: _isExporting
                                ? null
                                : () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ClayButton(
                            label: _isExporting ? 'Memproses...' : 'Gunakan Foto',
                            variant: ClayButtonVariant.primary,
                            isLoading: _isExporting,
                            onPressed: (_isExporting || _imageWidth == null)
                                ? null
                                : () => _confirmCrop(viewportSize),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CropToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _CropToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClayInsetBox(
        borderRadius: 999,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.labelMd.copyWith(color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleCropOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;

    final scrimPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: center, radius: radius));

    canvas.drawPath(
      scrimPath,
      Paint()..color = Colors.black.withValues(alpha: 0.52),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
