import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_animations.dart';
import '../../models/task.dart';
import '../../providers/projects_provider.dart';
import 'task_item.dart';

/// List of tasks for a project section (shows first task + pinned tasks)
class TaskList extends ConsumerWidget {
  final String? projectId;
  final List<Task>? tasks; // Direct tasks (takes precedence over projectId)
  final void Function(Task task)? onTaskTap;
  final bool showEmptyState; // Whether to show "No tasks yet" when empty

  const TaskList({
    super.key,
    this.projectId,
    this.tasks,
    this.onTaskTap,
    this.showEmptyState = true,
  }) : assert(projectId != null || tasks != null, 'Either projectId or tasks must be provided');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use direct tasks if provided, otherwise fetch from provider
    final List<Task> taskList;
    if (tasks != null) {
      taskList = tasks!;
    } else if (projectId != null) {
      taskList = ref.watch(visibleTasksProvider(projectId!));
    } else {
      taskList = [];
    }

    if (taskList.isEmpty) {
      if (showEmptyState) {
        return const _EmptyTaskList();
      }
      return const SizedBox.shrink();
    }

    return _StaticTaskList(
      tasks: taskList,
      onTaskTap: onTaskTap,
    );
  }
}

/// Static task list (home mode)
class _StaticTaskList extends StatelessWidget {
  final List<Task> tasks;
  final void Function(Task task)? onTaskTap;

  const _StaticTaskList({
    required this.tasks,
    this.onTaskTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: tasks.map((task) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: TaskItem(
            task: task,
            onTap: onTaskTap != null ? () => onTaskTap!(task) : null,
            showDragHandle: false,
          ),
        );
      }).toList(),
    );
  }
}

/// Empty state for task list
class _EmptyTaskList extends StatelessWidget {
  const _EmptyTaskList();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.lg,
        horizontal: AppSpacing.md,
      ),
      child: Center(
        child: Text(
          'No tasks yet',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

/// Animated task list with transitions
class AnimatedTaskList extends StatelessWidget {
  final List<Task> tasks;
  final void Function(Task task)? onTaskTap;
  final bool showDragHandle;

  const AnimatedTaskList({
    super.key,
    required this.tasks,
    this.onTaskTap,
    this.showDragHandle = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedList(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      initialItemCount: tasks.length,
      itemBuilder: (context, index, animation) {
        if (index >= tasks.length) return const SizedBox.shrink();
        final task = tasks[index];

        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-0.3, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: AppCurves.entrance,
          )),
          child: FadeTransition(
            opacity: animation,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: TaskItem(
                task: task,
                onTap: onTaskTap != null ? () => onTaskTap!(task) : null,
                showDragHandle: showDragHandle,
              ),
            ),
          ),
        );
      },
    );
  }
}
