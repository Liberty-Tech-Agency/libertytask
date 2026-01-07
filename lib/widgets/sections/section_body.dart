import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_animations.dart';

/// Animated section body that expands/collapses with content
class SectionBody extends StatelessWidget {
  final bool isExpanded;
  final Widget child;
  final Duration? duration;

  const SectionBody({
    super.key,
    required this.isExpanded,
    required this.child,
    this.duration,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      duration: duration ?? AppDurations.medium,
      firstCurve: AppCurves.standard,
      secondCurve: AppCurves.standard,
      sizeCurve: AppCurves.standard,
      crossFadeState:
          isExpanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
      firstChild: child,
      secondChild: const SizedBox.shrink(),
    );
  }
}

/// Section body with height animation (alternative to cross-fade)
class AnimatedSectionBody extends StatefulWidget {
  final bool isExpanded;
  final Widget child;
  final Duration? duration;

  const AnimatedSectionBody({
    super.key,
    required this.isExpanded,
    required this.child,
    this.duration,
  });

  @override
  State<AnimatedSectionBody> createState() => _AnimatedSectionBodyState();
}

class _AnimatedSectionBodyState extends State<AnimatedSectionBody>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heightFactor;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration ?? AppDurations.medium,
      vsync: this,
    );

    _heightFactor = _controller.drive(
      CurveTween(curve: AppCurves.standard),
    );

    _opacity = _controller.drive(
      Tween<double>(begin: 0.0, end: 1.0).chain(
        CurveTween(curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
      ),
    );

    if (widget.isExpanded) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(AnimatedSectionBody oldWidget) {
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: _heightFactor.value,
            child: FadeTransition(
              opacity: _opacity,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Section content wrapper with consistent padding
class SectionContent extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final double? spacing;

  const SectionContent({
    super.key,
    required this.children,
    this.padding,
    this.spacing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.only(
        left: AppSpacing.xs,
        right: AppSpacing.xs,
        bottom: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children.length > 1
            ? List.generate(
                children.length * 2 - 1,
                (index) {
                  if (index.isOdd) {
                    return SizedBox(height: spacing ?? AppSpacing.xs);
                  }
                  return children[index ~/ 2];
                },
              )
            : children,
      ),
    );
  }
}
