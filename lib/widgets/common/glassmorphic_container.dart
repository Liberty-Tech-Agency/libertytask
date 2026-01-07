import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';

/// Glassmorphic container with blur and subtle border
class GlassmorphicContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blurStrength;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final bool hasBorder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const GlassmorphicContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius = AppRadius.lg,
    this.blurStrength = 24.0,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.hasBorder = true,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    Widget content = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: blurStrength,
          sigmaY: blurStrength,
        ),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: backgroundColor ?? AppColors.surfaceWhite2,
            borderRadius: radius,
            border: hasBorder
                ? Border.all(
                    color: borderColor ?? AppColors.borderDefault,
                    width: borderWidth,
                  )
                : null,
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null || onLongPress != null) {
      return Padding(
        padding: margin ?? EdgeInsets.zero,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            borderRadius: radius,
            splashColor: AppColors.surfaceWhite10,
            highlightColor: AppColors.surfaceWhite5,
            child: content,
          ),
        ),
      );
    }

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: content,
    );
  }
}

/// Section container - wrapper for project sections with proper header support
///
/// Architecture:
/// 1. Outer Container: Border only (no background)
/// 2. ClipRRect: Clips children to rounded corners inside the border
/// 3. Children: Handle their own backgrounds (header=colored, body=glassmorphic)
///
/// This ensures the colored header fills edge-to-edge while the border
/// wraps everything cleanly.
class SectionContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const SectionContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.xxl);
    // Inner radius is slightly smaller to account for border width
    final innerRadius = BorderRadius.circular(AppRadius.xxl - 1.0);

    return Padding(
      padding: margin ?? const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      // Outer container: border only
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: AppColors.borderDefault,
            width: 1.0,
          ),
        ),
        // Clip children to rounded corners (inside the border)
        child: ClipRRect(
          borderRadius: innerRadius,
          child: padding != null
              ? Padding(padding: padding!, child: child)
              : child,
        ),
      ),
    );
  }
}

/// Card container - smaller glass container for individual items
class CardContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const CardContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      borderRadius: AppRadius.lg,
      padding: padding ?? const EdgeInsets.all(AppSpacing.sm),
      margin: margin,
      onTap: onTap,
      onLongPress: onLongPress,
      child: child,
    );
  }
}

/// Elevated glass container with stronger background
class ElevatedGlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;

  const ElevatedGlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = AppRadius.lg,
  });

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      borderRadius: borderRadius,
      backgroundColor: AppColors.surfaceWhite5,
      borderColor: AppColors.borderHover,
      padding: padding,
      margin: margin,
      child: child,
    );
  }
}
