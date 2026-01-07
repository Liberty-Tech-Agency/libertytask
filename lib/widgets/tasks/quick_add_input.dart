import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_animations.dart';
import '../../providers/tasks_provider.dart';

/// Quick-add task input with animated focus state
class QuickAddInput extends ConsumerStatefulWidget {
  final String projectId;
  final String? clientId;
  final String? subcategoryId;
  final String placeholder;
  final VoidCallback? onTaskAdded;

  const QuickAddInput({
    super.key,
    required this.projectId,
    this.clientId,
    this.subcategoryId,
    this.placeholder = 'Add a task...',
    this.onTaskAdded,
  });

  @override
  ConsumerState<QuickAddInput> createState() => _QuickAddInputState();
}

class _QuickAddInputState extends ConsumerState<QuickAddInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    setState(() => _isFocused = _focusNode.hasFocus);
  }

  void _handleSubmit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    ref.read(taskOperationsProvider).quickAddTask(
          projectId: widget.projectId,
          title: text,
          clientId: widget.clientId,
          subcategoryId: widget.subcategoryId,
        );

    _controller.clear();
    widget.onTaskAdded?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.quickAddHeight,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite2,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: _isFocused ? AppColors.borderFocus : AppColors.borderDefault,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Plus icon
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            child: Icon(
              _isFocused ? Icons.add_circle : Icons.add_circle_outline,
              size: 20,
              color: _isFocused ? AppColors.cyan400 : AppColors.textMuted,
            ),
          ),

          // Text input
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              style: AppTypography.bodyMedium,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: widget.placeholder,
                hintStyle: AppTypography.placeholder,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                ),
                isDense: true,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _handleSubmit(),
            ),
          ),

          // Submit button (visible when focused)
          if (_isFocused)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: _SubmitButton(onTap: _handleSubmit),
            )
          else
            const SizedBox(width: AppSpacing.md),
        ],
      ),
    );
  }
}

/// Submit button for quick-add input
class _SubmitButton extends StatefulWidget {
  final VoidCallback onTap;

  const _SubmitButton({required this.onTap});

  @override
  State<_SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<_SubmitButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDurations.buttonPress,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: AppCurves.standard),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails _) {
    _controller.reverse();
    widget.onTap();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: AppSpacing.quickAddButtonSize,
          height: AppSpacing.quickAddButtonSize,
          decoration: BoxDecoration(
            gradient: AppColors.cyanGradient,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: const Icon(
            Icons.arrow_forward,
            size: 16,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// Minimal quick-add button (for compact layouts)
class QuickAddButton extends StatelessWidget {
  final VoidCallback onTap;

  const QuickAddButton({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite5,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: AppColors.borderDefault,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add,
              size: 18,
              color: AppColors.textMuted,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Add task',
              style: AppTypography.caption.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
