import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_animations.dart';
import '../../models/task.dart';

/// Urgency indicator badge with pulse animation for high priority
class UrgencyIndicator extends StatefulWidget {
  final Urgency urgency;
  final double size;
  final bool showPulse;

  const UrgencyIndicator({
    super.key,
    required this.urgency,
    this.size = AppSpacing.urgencyIndicatorSize,
    this.showPulse = true,
  });

  @override
  State<UrgencyIndicator> createState() => _UrgencyIndicatorState();
}

class _UrgencyIndicatorState extends State<UrgencyIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: AppDurations.urgencyPulse,
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Only animate for high urgency
    if (widget.urgency == Urgency.high && widget.showPulse) {
      _pulseController.repeat();
    }
  }

  @override
  void didUpdateWidget(UrgencyIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.urgency != oldWidget.urgency ||
        widget.showPulse != oldWidget.showPulse) {
      if (widget.urgency == Urgency.high && widget.showPulse) {
        _pulseController.repeat();
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Low urgency has no indicator
    if (widget.urgency == Urgency.low) {
      return SizedBox(width: widget.size, height: widget.size);
    }

    final color = AppColors.getUrgencyColor(widget.urgency.value);
    final bgColor = AppColors.getUrgencyBackgroundColor(widget.urgency.value);
    final borderColor = AppColors.getUrgencyBorderColor(widget.urgency.value);

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse glow effect for high urgency
          if (widget.urgency == Urgency.high && widget.showPulse)
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Container(
                  width: widget.size + (_pulseAnimation.value * 8),
                  height: widget.size + (_pulseAnimation.value * 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.roseGlow.withAlpha(
                      ((1 - _pulseAnimation.value) * 0.4 * 255).round(),
                    ),
                  ),
                );
              },
            ),

          // Badge background
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: borderColor),
            ),
            child: Center(
              child: Text(
                widget.urgency.iconText,
                style: AppTypography.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact urgency dot indicator
class UrgencyDot extends StatelessWidget {
  final Urgency urgency;
  final double size;

  const UrgencyDot({
    super.key,
    required this.urgency,
    this.size = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    if (urgency == Urgency.low) {
      return const SizedBox.shrink();
    }

    final color = AppColors.getUrgencyColor(urgency.value);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Urgency selector for task editing
class UrgencySelector extends StatelessWidget {
  final Urgency selectedUrgency;
  final ValueChanged<Urgency> onChanged;

  const UrgencySelector({
    super.key,
    required this.selectedUrgency,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: Urgency.values.map((urgency) {
        final isSelected = urgency == selectedUrgency;
        final color = AppColors.getUrgencyColor(urgency.value);
        final bgColor = AppColors.getUrgencyBackgroundColor(urgency.value);

        return Padding(
          padding: const EdgeInsets.only(right: AppSpacing.xs),
          child: GestureDetector(
            onTap: () => onChanged(urgency),
            child: AnimatedContainer(
              duration: AppDurations.fast,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: isSelected ? bgColor : AppColors.surfaceWhite5,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: isSelected
                      ? color.withAlpha(102) // 40%
                      : AppColors.borderDefault,
                ),
              ),
              child: Text(
                urgency.displayText,
                style: AppTypography.caption.copyWith(
                  color: isSelected ? color : AppColors.textMuted,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
