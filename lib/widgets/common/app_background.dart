import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// App background with gradient and optional glow orbs
class AppBackground extends StatelessWidget {
  final Widget child;
  final bool showGlowOrbs;

  const AppBackground({
    super.key,
    required this.child,
    this.showGlowOrbs = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Stack(
        children: [
          // Subtle grid pattern overlay
          if (showGlowOrbs) const _GridPattern(),

          // Glow orbs
          if (showGlowOrbs) ...[
            const _GlowOrb(
              color: AppColors.cyan500,
              size: 300,
              top: -100,
              right: -100,
              opacity: 0.08,
            ),
            const _GlowOrb(
              color: AppColors.violet500,
              size: 250,
              bottom: 100,
              left: -80,
              opacity: 0.06,
            ),
            const _GlowOrb(
              color: AppColors.emerald500,
              size: 200,
              bottom: -50,
              right: 50,
              opacity: 0.05,
            ),
          ],

          // Main content
          child,
        ],
      ),
    );
  }
}

/// Subtle grid pattern overlay
class _GridPattern extends StatelessWidget {
  const _GridPattern();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(
        painter: _GridPatternPainter(),
      ),
    );
  }
}

class _GridPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gridLineColor
      ..strokeWidth = 0.5;

    const spacing = 40.0;

    // Vertical lines
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Animated glow orb for background decoration
class _GlowOrb extends StatelessWidget {
  final Color color;
  final double size;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final double opacity;

  const _GlowOrb({
    required this.color,
    required this.size,
    this.top,
    this.bottom,
    this.left,
    this.right,
    this.opacity = 0.1,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withAlpha((opacity * 255).round()),
              color.withAlpha((opacity * 0.5 * 255).round()),
              Colors.transparent,
            ],
            stops: const [0.0, 0.4, 1.0],
          ),
        ),
      ),
    );
  }
}

