import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_animations.dart';
import '../../models/task.dart';
import '../../providers/projects_provider.dart';
import '../common/animated_checkbox.dart';

/// Subtask item row in task detail modal
class SubtaskItem extends ConsumerWidget {
  final Subtask subtask;
  final String projectId;
  final String taskId;
  final VoidCallback? onDelete;

  const SubtaskItem({
    super.key,
    required this.subtask,
    required this.projectId,
    required this.taskId,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SubtaskItemContent(
      subtask: subtask,
      onToggle: () {
        ref.read(projectsProvider.notifier).toggleSubtaskCompletion(
              projectId,
              taskId,
              subtask.id,
            );
      },
      onDelete: onDelete,
    );
  }
}

class _SubtaskItemContent extends StatefulWidget {
  final Subtask subtask;
  final VoidCallback onToggle;
  final VoidCallback? onDelete;

  const _SubtaskItemContent({
    required this.subtask,
    required this.onToggle,
    this.onDelete,
  });

  @override
  State<_SubtaskItemContent> createState() => _SubtaskItemContentState();
}

class _SubtaskItemContentState extends State<_SubtaskItemContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _strikethroughAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDurations.medium,
      vsync: this,
    );

    _strikethroughAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.6).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    if (widget.subtask.isCompleted) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_SubtaskItemContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.subtask.isCompleted != oldWidget.subtask.isCompleted) {
      if (widget.subtask.isCompleted) {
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
        return Opacity(
          opacity: _opacityAnimation.value,
          child: Container(
            height: AppSpacing.subtaskItemHeight,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
            ),
            child: Row(
              children: [
                // Checkbox
                CircularAnimatedCheckbox(
                  isChecked: widget.subtask.isCompleted,
                  onChanged: (_) => widget.onToggle(),
                  size: 18,
                ),

                const SizedBox(width: AppSpacing.sm),

                // Title with strikethrough
                Expanded(
                  child: Stack(
                    children: [
                      Text(
                        widget.subtask.title,
                        style: AppTypography.bodySmall.copyWith(
                          color: widget.subtask.isCompleted
                              ? AppColors.textMuted
                              : AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (_strikethroughAnimation.value > 0)
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _StrikethroughPainter(
                              progress: _strikethroughAnimation.value,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Delete button
                if (widget.onDelete != null)
                  IconButton(
                    onPressed: widget.onDelete,
                    icon: const Icon(Icons.close),
                    iconSize: 16,
                    color: AppColors.textMuted,
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Custom painter for animated strikethrough
class _StrikethroughPainter extends CustomPainter {
  final double progress;
  final Color color;

  _StrikethroughPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final y = size.height / 2;
    final endX = size.width * progress;

    canvas.drawLine(
      Offset(0, y),
      Offset(endX, y),
      paint,
    );
  }

  @override
  bool shouldRepaint(_StrikethroughPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

/// Add subtask input
class AddSubtaskInput extends StatefulWidget {
  final Function(String title) onAdd;

  const AddSubtaskInput({
    super.key,
    required this.onAdd,
  });

  @override
  State<AddSubtaskInput> createState() => _AddSubtaskInputState();
}

class _AddSubtaskInputState extends State<AddSubtaskInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _isEditing = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onAdd(text);
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isEditing) {
      return GestureDetector(
        onTap: () {
          setState(() => _isEditing = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _focusNode.requestFocus();
          });
        },
        child: Container(
          height: AppSpacing.subtaskItemHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: [
              Icon(
                Icons.add_circle_outline,
                size: 18,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Add subtask',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: AppSpacing.subtaskItemHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          Icon(
            Icons.add_circle,
            size: 18,
            color: AppColors.cyan400,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              style: AppTypography.bodySmall,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Subtask title',
                hintStyle: AppTypography.placeholder.copyWith(fontSize: 14),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _handleSubmit(),
              onEditingComplete: () {
                if (_controller.text.trim().isEmpty) {
                  setState(() => _isEditing = false);
                }
              },
            ),
          ),
          IconButton(
            onPressed: () {
              _handleSubmit();
              setState(() => _isEditing = false);
            },
            icon: const Icon(Icons.check),
            iconSize: 18,
            color: AppColors.cyan400,
            padding: const EdgeInsets.all(AppSpacing.xs),
            constraints: const BoxConstraints(
              minWidth: 28,
              minHeight: 28,
            ),
          ),
        ],
      ),
    );
  }
}
