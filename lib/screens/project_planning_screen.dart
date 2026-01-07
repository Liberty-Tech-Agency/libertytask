import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../core/constants/app_constants.dart';
import '../models/project.dart';
import '../models/subcategory.dart';
import '../providers/projects_provider.dart';
import '../widgets/common/app_background.dart';
import '../widgets/tasks/task_item.dart';
import '../widgets/tasks/quick_add_input.dart';
import '../widgets/modals/task_detail_modal.dart';
import '../widgets/modals/project_edit_modal.dart';

/// Per-project planning screen with drag-drop reordering and pin toggle
class ProjectPlanningScreen extends ConsumerWidget {
  final String projectId;

  const ProjectPlanningScreen({
    super.key,
    required this.projectId,
  });

  static Future<void> show(BuildContext context, String projectId) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProjectPlanningScreen(projectId: projectId),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId));

    if (project == null) {
      return const Scaffold(
        body: Center(child: Text('Project not found')),
      );
    }

    return Scaffold(
      body: AppBackground(
        showGlowOrbs: false,
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _PlanningHeader(
                title: project.name,
                onBack: () => Navigator.of(context).pop(),
              ),

              // Content
              Expanded(
                child: _PlanningContent(projectId: projectId),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Planning screen header with back button
class _PlanningHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const _PlanningHeader({
    required this.title,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.headerHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            color: AppColors.textSecondary,
          ),

          const SizedBox(width: AppSpacing.xs),

          // Title
          Expanded(
            child: Text(
              title,
              style: AppTypography.heading2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Planning mode indicator
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.violet500.withAlpha(51),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: AppColors.violet500.withAlpha(102),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.edit_calendar,
                  size: 16,
                  color: AppColors.violet400,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Planning',
                  style: AppTypography.buttonSmall.copyWith(
                    color: AppColors.violet400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Planning content with reorderable task list organized by subcategories
class _PlanningContent extends ConsumerWidget {
  final String projectId;

  const _PlanningContent({required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId));

    if (project == null) {
      return const Center(child: Text('Project not found'));
    }

    // Get project-level tasks (no subcategory)
    final projectLevelTasks = ref.watch(projectLevelTasksProvider(projectId));

    // Check if project has subcategories
    final hasSubcategories = project.subcategories.isNotEmpty;

    return Column(
      children: [
        // Instructions
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 16,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Drag to reorder. Tap link icon to pin tasks to home.',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Task list organized by subcategories
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Project-level tasks section
                if (projectLevelTasks.isNotEmpty || !hasSubcategories) ...[
                  _SectionLabel(
                    label: hasSubcategories ? 'Project Tasks' : 'All Tasks',
                    count: projectLevelTasks.length,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  // Reorderable list for project-level tasks
                  _ReorderableTaskSection(
                    projectId: projectId,
                    subcategoryId: null,
                    tasks: projectLevelTasks,
                  ),
                  // Quick add for project level
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.md),
                    child: QuickAddInput(
                      projectId: projectId,
                      placeholder: 'Add task to ${project.name}...',
                    ),
                  ),
                ],

                // Subcategory sections
                if (hasSubcategories)
                  ...project.subcategories.map((subcategory) =>
                    _SubcategoryPlanningSection(
                      project: project,
                      subcategory: subcategory,
                    ),
                  ),

                // Add subcategory button
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: _AddSubcategoryButton(
                    onTap: () => ProjectEditModal.showCreateSubcategory(context, project),
                  ),
                ),

                // Empty state if no tasks anywhere
                if (projectLevelTasks.isEmpty && !hasSubcategories)
                  _EmptyState(),

                // Bottom padding
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Reorderable task section for a group of tasks
class _ReorderableTaskSection extends ConsumerWidget {
  final String projectId;
  final String? subcategoryId;
  final List<dynamic> tasks;

  const _ReorderableTaskSection({
    required this.projectId,
    required this.subcategoryId,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (tasks.isEmpty) {
      return const SizedBox.shrink();
    }

    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      proxyDecorator: (child, index, animation) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final scale = 1.0 + (animation.value * 0.02);
            return Transform.scale(
              scale: scale,
              child: Material(
                color: Colors.transparent,
                elevation: animation.value * 4,
                shadowColor: Colors.black26,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: child,
              ),
            );
          },
          child: child,
        );
      },
      itemCount: tasks.length,
      onReorder: (oldIndex, newIndex) {
        // Adjust for the way ReorderableListView handles indices
        if (newIndex > oldIndex) {
          newIndex -= 1;
        }
        ref.read(projectsProvider.notifier).reorderTasksInGroup(
          projectId,
          subcategoryId,
          oldIndex,
          newIndex,
        );
      },
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Padding(
          key: ValueKey(task.id),
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: ReorderableDragStartListener(
            index: index,
            child: TaskItem(
              task: task,
              onTap: () => TaskDetailModal.show(context, task),
              showDragHandle: true,
              showPinButton: true,
            ),
          ),
        );
      },
    );
  }
}

/// Section label for planning mode
class _SectionLabel extends StatelessWidget {
  final String label;
  final int count;

  const _SectionLabel({
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: AppTypography.label.copyWith(
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite5,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Text(
            count.toString(),
            style: AppTypography.caption.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

/// Subcategory section in planning mode
class _SubcategoryPlanningSection extends ConsumerWidget {
  final Project project;
  final Subcategory subcategory;

  const _SubcategoryPlanningSection({
    required this.project,
    required this.subcategory,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(subcategoryTasksProvider((project.id, subcategory.id)));
    final colors = AppColors.deriveSubcategoryColors(project.color);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Subcategory header (tappable for editing)
        GestureDetector(
          onTap: () => ProjectEditModal.showEditSubcategory(context, project, subcategory),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Row(
              children: [
                Text(
                  subcategory.name,
                  style: AppTypography.heading2.copyWith(
                    color: colors.text,
                  ),
                ),
                const Spacer(),
                // Edit icon hint
                Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: colors.text.withAlpha(120),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.accent.withAlpha(51),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text(
                    tasks.length.toString(),
                    style: AppTypography.caption.copyWith(
                      color: colors.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.sm),

        // Subcategory tasks (reorderable)
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.md),
          child: _ReorderableTaskSection(
            projectId: project.id,
            subcategoryId: subcategory.id,
            tasks: tasks,
          ),
        ),

        // Quick add for subcategory
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.md,
            top: AppSpacing.sm,
            bottom: AppSpacing.lg,
          ),
          child: QuickAddInput(
            projectId: project.id,
            subcategoryId: subcategory.id,
            placeholder: 'Add task to ${subcategory.name}...',
          ),
        ),
      ],
    );
  }
}

/// Button to add a new subcategory
class _AddSubcategoryButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddSubcategoryButton({required this.onTap});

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
          color: AppColors.surfaceWhite2,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: AppColors.borderDefault,
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add,
              size: 18,
              color: AppColors.textMuted,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Add subcategory',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty state when no tasks
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.task_alt,
            size: 48,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No tasks yet',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Add a task below to get started',
            style: AppTypography.caption.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

