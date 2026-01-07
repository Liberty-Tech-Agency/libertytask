import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_animations.dart';

/// Collapsible section header with chevron animation
class SectionHeader extends StatefulWidget {
  final String title;
  final bool isExpanded;
  final VoidCallback onToggle;
  final int? taskCount;
  final VoidCallback? onPlanTap;
  final Widget? trailing;
  final String? projectId;
  final ProjectHeaderColors? colors; // Direct colors (takes precedence over projectId)
  final void Function(Offset position)? onLongPress; // For context menu
  final bool isSubcategory; // Styling variant for subcategories

  const SectionHeader({
    super.key,
    required this.title,
    required this.isExpanded,
    required this.onToggle,
    this.taskCount,
    this.onPlanTap,
    this.trailing,
    this.projectId,
    this.colors,
    this.onLongPress,
    this.isSubcategory = false,
  });

  @override
  State<SectionHeader> createState() => _SectionHeaderState();
}

class _SectionHeaderState extends State<SectionHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDurations.medium,
      vsync: this,
    );

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.5, // 180 degrees
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: AppCurves.standard,
    ));

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: AppCurves.standard,
    ));

    if (widget.isExpanded) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(SectionHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      if (widget.isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get colors: direct colors take precedence, then projectId lookup
    final colors = widget.colors ??
        (widget.projectId != null
            ? AppColors.getProjectColors(widget.projectId!)
            : null);

    // Adjust styling for subcategories
    final titleStyle = widget.isSubcategory
        ? AppTypography.heading2.copyWith(
            color: colors?.text ?? AppColors.textPrimary,
          )
        : AppTypography.heading3.copyWith(
            color: colors?.text ?? AppColors.textPrimary,
          );

    final iconSize = widget.isSubcategory ? 20.0 : 24.0;

    return GestureDetector(
      onTap: widget.onToggle,
      onLongPressStart: widget.onLongPress != null
          ? (details) => widget.onLongPress!(details.globalPosition)
          : null,
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          decoration: colors != null
              ? BoxDecoration(
                  color: colors.background,
                  // Only subcategories need their own border radius
                  // Project headers rely on parent ClipRRect for corner rounding
                  borderRadius: widget.isSubcategory
                      ? BorderRadius.circular(AppRadius.lg)
                      : null,
                )
              : null,
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: widget.isSubcategory ? AppSpacing.xs : AppSpacing.sm,
          ),
          child: Row(
            children: [
              // Chevron icon with rotation
              RotationTransition(
                turns: _rotationAnimation,
                child: Icon(
                  Icons.expand_more,
                  size: iconSize,
                  color: colors?.text.withAlpha(180) ?? AppColors.textMuted,
                ),
              ),

              const SizedBox(width: AppSpacing.xs),

              // Title
              Expanded(
                child: Text(
                  widget.title,
                  style: titleStyle,
                ),
              ),

              // Task count badge
              if (widget.taskCount != null && widget.taskCount! > 0)
                _TaskCountBadge(
                  count: widget.taskCount!,
                  backgroundColor: colors?.accent.withAlpha(51),
                  textColor: colors?.text,
                ),

              // Plan button (not shown for subcategories)
              if (widget.onPlanTap != null && !widget.isSubcategory) ...[
                const SizedBox(width: AppSpacing.sm),
                _PlanButton(
                  onTap: widget.onPlanTap!,
                  iconColor: colors?.text.withAlpha(180),
                  backgroundColor: colors?.accent.withAlpha(51),
                ),
              ],

              // Optional trailing widget
              if (widget.trailing != null) widget.trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

/// Task count badge
class _TaskCountBadge extends StatelessWidget {
  final int count;
  final Color? backgroundColor;
  final Color? textColor;

  const _TaskCountBadge({
    required this.count,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.surfaceWhite5,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        count.toString(),
        style: AppTypography.caption.copyWith(
          color: textColor ?? AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Plan button for navigating to planning mode
class _PlanButton extends StatelessWidget {
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? backgroundColor;

  const _PlanButton({
    required this.onTap,
    this.iconColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.surfaceWhite5,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: iconColor?.withAlpha(51) ?? AppColors.borderDefault,
          ),
        ),
        child: Icon(
          Icons.edit_calendar_outlined,
          size: 16,
          color: iconColor ?? AppColors.textMuted,
        ),
      ),
    );
  }
}

/// Minimal section header for sub-sections
class MinimalSectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const MinimalSectionHeader({
    super.key,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          title,
          style: AppTypography.label.copyWith(
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
