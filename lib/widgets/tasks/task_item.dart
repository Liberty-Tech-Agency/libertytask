import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_animations.dart';
import '../../models/task.dart';
import '../../providers/projects_provider.dart';

/// Single task item row with title and completion checkbox
class TaskItem extends ConsumerWidget {
  final Task task;
  final VoidCallback? onTap;
  final bool showDragHandle;
  final bool showPinButton;
  final bool isDragging;

  const TaskItem({
    super.key,
    required this.task,
    this.onTap,
    this.showDragHandle = false,
    this.showPinButton = false,
    this.isDragging = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnimatedContainer(
      duration: AppDurations.fast,
      curve: AppCurves.standard,
      transform: isDragging
          ? Matrix4.diagonal3Values(1.02, 1.02, 1.0)
          : Matrix4.identity(),
      decoration: BoxDecoration(
        color: isDragging ? AppColors.surfaceWhite8 : AppColors.surfaceWhite2,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: isDragging ? AppColors.borderHover : Colors.transparent,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          splashColor: AppColors.surfaceWhite10,
          highlightColor: AppColors.surfaceWhite5,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.taskItemPaddingH,
              vertical: AppSpacing.taskItemPaddingV,
            ),
            child: Row(
              children: [
                // Drag handle (visible in planning mode)
                if (showDragHandle) ...[
                  Icon(
                    Icons.drag_indicator,
                    size: AppSpacing.dragHandleSize,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],

                // Task title
                Expanded(
                  child: Text(
                    task.title,
                    style: AppTypography.bodyMedium.copyWith(
                      color: task.isCompleted
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                    maxLines: AppSizes.taskTitleMaxLines,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                const SizedBox(width: AppSpacing.sm),

                // Pin button (visible in planning mode)
                if (showPinButton) ...[
                  _PinButton(
                    isPinned: task.isPinned,
                    onTap: () {
                      ref.read(projectsProvider.notifier).toggleTaskPinned(
                            task.projectId,
                            task.id,
                          );
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],

                // Completion checkbox
                _CompletionCheckbox(
                  isCompleted: task.isCompleted,
                  onTap: () {
                    ref.read(projectsProvider.notifier).toggleTaskCompletion(
                          task.projectId,
                          task.id,
                        );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Completion checkbox that toggles between todo and done
class _CompletionCheckbox extends StatelessWidget {
  final bool isCompleted;
  final VoidCallback onTap;

  const _CompletionCheckbox({
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Icon(
          isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 22,
          color: isCompleted ? AppColors.emerald400 : AppColors.textMuted,
        ),
      ),
    );
  }
}

/// Pin/link button for planning mode
class _PinButton extends StatelessWidget {
  final bool isPinned;
  final VoidCallback onTap;

  const _PinButton({
    required this.isPinned,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Icon(
          isPinned ? Icons.link : Icons.link_off,
          size: 20,
          color: isPinned ? AppColors.cyan400 : AppColors.textMuted,
        ),
      ),
    );
  }
}

/// Compact task item for modals
class CompactTaskItem extends ConsumerWidget {
  final Task task;
  final VoidCallback? onTap;

  const CompactTaskItem({
    super.key,
    required this.task,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              // Completion icon
              Icon(
                task.isCompleted
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                size: 16,
                color: task.isCompleted ? AppColors.emerald400 : AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.sm),

              // Title
              Expanded(
                child: Text(
                  task.title,
                  style: AppTypography.bodySmall.copyWith(
                    color: task.isCompleted
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
