import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_animations.dart';

/// Animated checkbox with scale and fill animations
class AnimatedCheckbox extends StatefulWidget {
  final bool isChecked;
  final ValueChanged<bool>? onChanged;
  final double size;
  final Color? checkColor;
  final Color? activeColor;
  final Color? borderColor;

  const AnimatedCheckbox({
    super.key,
    required this.isChecked,
    this.onChanged,
    this.size = 22.0,
    this.checkColor,
    this.activeColor,
    this.borderColor,
  });

  @override
  State<AnimatedCheckbox> createState() => _AnimatedCheckboxState();
}

class _AnimatedCheckboxState extends State<AnimatedCheckbox>
    with TickerProviderStateMixin {
  late AnimationController _fillController;
  late AnimationController _checkController;
  late Animation<double> _fillAnimation;
  late Animation<double> _checkAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Fill animation controller
    _fillController = AnimationController(
      duration: AppDurations.fast,
      vsync: this,
    );

    // Checkmark animation controller
    _checkController = AnimationController(
      duration: AppDurations.standard,
      vsync: this,
    );

    // Fill grows from 0 to 1
    _fillAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fillController, curve: AppCurves.standard),
    );

    // Checkmark draws from 0 to 1
    _checkAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _checkController, curve: AppCurves.spring),
    );

    // Scale animation for tap feedback
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _fillController, curve: AppCurves.standard),
    );

    // Set initial state
    if (widget.isChecked) {
      _fillController.value = 1.0;
      _checkController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(AnimatedCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isChecked != oldWidget.isChecked) {
      _animateToState(widget.isChecked);
    }
  }

  void _animateToState(bool checked) {
    if (checked) {
      _fillController.forward().then((_) {
        _checkController.forward();
      });
    } else {
      _checkController.reverse().then((_) {
        _fillController.reverse();
      });
    }
  }

  @override
  void dispose() {
    _fillController.dispose();
    _checkController.dispose();
    super.dispose();
  }

  void _handleTap() {
    widget.onChanged?.call(!widget.isChecked);
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = widget.activeColor ?? AppColors.cyan500;
    final borderColor = widget.borderColor ?? AppColors.borderHover;
    final checkColor = widget.checkColor ?? Colors.white;

    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_fillController, _checkController]),
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 - (_scaleAnimation.value - 1.0).abs() * 0.1,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: Color.lerp(
                  Colors.transparent,
                  activeColor,
                  _fillAnimation.value,
                ),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: Color.lerp(
                    borderColor,
                    activeColor,
                    _fillAnimation.value,
                  )!,
                  width: 2,
                ),
              ),
              child: _fillAnimation.value > 0.5
                  ? CustomPaint(
                      painter: _CheckmarkPainter(
                        progress: _checkAnimation.value,
                        color: checkColor,
                        strokeWidth: 2.5,
                      ),
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}

/// Custom painter for the checkmark
class _CheckmarkPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _CheckmarkPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();

    // Checkmark points (relative to size)
    final startX = size.width * 0.2;
    final startY = size.height * 0.5;
    final midX = size.width * 0.4;
    final midY = size.height * 0.7;
    final endX = size.width * 0.8;
    final endY = size.height * 0.3;

    path.moveTo(startX, startY);

    if (progress < 0.5) {
      // Draw first segment
      final segmentProgress = progress * 2;
      path.lineTo(
        startX + (midX - startX) * segmentProgress,
        startY + (midY - startY) * segmentProgress,
      );
    } else {
      // Draw first segment complete
      path.lineTo(midX, midY);

      // Draw second segment
      final segmentProgress = (progress - 0.5) * 2;
      path.lineTo(
        midX + (endX - midX) * segmentProgress,
        midY + (endY - midY) * segmentProgress,
      );
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Circular checkbox variant
class CircularAnimatedCheckbox extends StatelessWidget {
  final bool isChecked;
  final ValueChanged<bool>? onChanged;
  final double size;
  final Color? checkColor;
  final Color? activeColor;
  final Color? borderColor;

  const CircularAnimatedCheckbox({
    super.key,
    required this.isChecked,
    this.onChanged,
    this.size = 22.0,
    this.checkColor,
    this.activeColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = this.activeColor ?? AppColors.cyan500;
    final borderColor = this.borderColor ?? AppColors.borderHover;
    final checkColor = this.checkColor ?? Colors.white;

    return GestureDetector(
      onTap: () => onChanged?.call(!isChecked),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        curve: AppCurves.standard,
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isChecked ? activeColor : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: isChecked ? activeColor : borderColor,
            width: 2,
          ),
        ),
        child: AnimatedOpacity(
          duration: AppDurations.fast,
          opacity: isChecked ? 1.0 : 0.0,
          child: Icon(
            Icons.check,
            size: size * 0.6,
            color: checkColor,
          ),
        ),
      ),
    );
  }
}
