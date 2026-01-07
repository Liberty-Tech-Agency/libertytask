import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../models/task.dart';
import '../../providers/projects_provider.dart';
import '../../providers/tasks_provider.dart';
import 'subtask_item.dart';
import 'delete_confirmation.dart';

/// Task detail bottom sheet modal
class TaskDetailModal extends ConsumerWidget {
  final Task task;

  const TaskDetailModal({
    super.key,
    required this.task,
  });

  /// Show modal for task details
  static Future<void> show(BuildContext context, Task task) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskDetailModal(task: task),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch for task updates
    final updatedTask = ref.watch(taskProvider((task.projectId, task.id)));
    final currentTask = updatedTask ?? task;

    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      behavior: HitTestBehavior.opaque,
      child: GestureDetector(
        onTap: () {}, // Absorb taps on the sheet itself
        child: DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: AppSizes.modalMaxHeightPercent,
          builder: (context, scrollController) {
            return _TaskDetailContent(
              task: currentTask,
              scrollController: scrollController,
            );
          },
        ),
      ),
    );
  }
}

class _TaskDetailContent extends ConsumerWidget {
  final Task task;
  final ScrollController scrollController;

  const _TaskDetailContent({
    required this.task,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary.withAlpha(242), // 95%
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xxxl),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          const _DragHandle(),

          // Content
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.modalPaddingH,
              ),
              children: [
                // Task header
                _TaskHeader(task: task),

                const SizedBox(height: AppSpacing.lg),

                // Subtasks section
                _SubtasksSection(task: task),

                const SizedBox(height: AppSpacing.xxl),

                // Delete button
                _DeleteButton(task: task),

                // Bottom padding
                SizedBox(
                  height: MediaQuery.of(context).padding.bottom + AppSpacing.lg,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Drag handle for modal
class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Container(
        width: AppSpacing.modalDragHandleWidth,
        height: AppSpacing.modalDragHandleHeight,
        decoration: BoxDecoration(
          color: AppColors.slate600,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
    );
  }
}

/// Task header with completion checkbox and title
class _TaskHeader extends ConsumerWidget {
  final Task task;

  const _TaskHeader({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Completion checkbox (tap to toggle)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: GestureDetector(
            onTap: () {
              ref.read(projectsProvider.notifier).toggleTaskCompletion(
                    task.projectId,
                    task.id,
                  );
            },
            child: Icon(
              task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 26,
              color: task.isCompleted ? AppColors.emerald400 : AppColors.textMuted,
            ),
          ),
        ),

        const SizedBox(width: AppSpacing.md),

        // Title
        Expanded(
          child: Text(
            task.title,
            style: AppTypography.heading2.copyWith(
              decoration: task.isCompleted
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
              color: task.isCompleted
                  ? AppColors.textMuted
                  : AppColors.textPrimary,
            ),
            maxLines: AppSizes.modalTitleMaxLines,
          ),
        ),
      ],
    );
  }
}

/// Subtasks section
class _SubtasksSection extends ConsumerWidget {
  final Task task;

  const _SubtasksSection({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Text(
              'Subtasks',
              style: AppTypography.label.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (task.subtasks.isNotEmpty)
              Text(
                '${task.completedSubtasksCount}/${task.totalSubtasksCount}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        // Subtask list
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite2,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            children: [
              // Existing subtasks
              ...task.subtasks.map((subtask) {
                return SubtaskItem(
                  subtask: subtask,
                  projectId: task.projectId,
                  taskId: task.id,
                  onDelete: () {
                    ref.read(taskOperationsProvider).deleteSubtask(
                          task.projectId,
                          task.id,
                          subtask.id,
                        );
                  },
                );
              }),

              // Divider if there are subtasks
              if (task.subtasks.isNotEmpty)
                Divider(
                  height: 1,
                  color: AppColors.borderDefault,
                ),

              // Add subtask input
              AddSubtaskInput(
                onAdd: (title) {
                  ref.read(taskOperationsProvider).addSubtask(
                        task.projectId,
                        task.id,
                        title,
                      );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Delete button
class _DeleteButton extends ConsumerWidget {
  final Task task;

  const _DeleteButton({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: TextButton.icon(
        onPressed: () async {
          final confirmed = await DeleteConfirmationDialog.show(
            context,
            title: 'Delete Task',
            message: 'Are you sure you want to delete "${task.title}"?',
          );

          if (confirmed == true && context.mounted) {
            ref.read(taskOperationsProvider).deleteTask(
                  task.projectId,
                  task.id,
                );
            Navigator.of(context).pop();
          }
        },
        icon: Icon(
          Icons.delete_outline,
          size: 18,
          color: AppColors.rose400,
        ),
        label: Text(
          'Delete Task',
          style: AppTypography.buttonMedium.copyWith(
            color: AppColors.rose400,
          ),
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
        ),
      ),
    );
  }
}
