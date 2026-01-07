import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../models/project.dart';
import '../../models/subcategory.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/projects_provider.dart';
import '../common/context_menu.dart';
import '../tasks/task_list.dart';
import '../modals/project_edit_modal.dart';
import '../modals/delete_confirmation.dart';
import 'section_header.dart';
import 'section_body.dart';

/// Subcategory section within a project
class SubcategorySection extends ConsumerWidget {
  final Project project;
  final Subcategory subcategory;

  const SubcategorySection({
    super.key,
    required this.project,
    required this.subcategory,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expansionKey = 'subcategory:${subcategory.id}';
    final isExpanded = ref.watch(isSectionExpandedProvider(expansionKey));
    // Use visible tasks provider (first task + pinned only) for home screen
    final tasks = ref.watch(visibleSubcategoryTasksProvider((project.id, subcategory.id)));
    // Get total count for the badge (all incomplete tasks, not just visible)
    final totalTaskCount = ref.watch(subcategoryTaskCountProvider((project.id, subcategory.id)));

    // Derive colors from parent project
    final colors = AppColors.deriveSubcategoryColors(project.color);

    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.md,
        top: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Subcategory header
          SectionHeader(
            title: subcategory.name,
            isExpanded: isExpanded,
            onToggle: () {
              ref.read(appStateProvider.notifier).toggleSection(expansionKey);
            },
            taskCount: totalTaskCount,
            colors: colors,
            isSubcategory: true,
            onLongPress: (position) {
              _showContextMenu(context, ref, position);
            },
          ),

          // Subcategory body with tasks
          SectionBody(
            isExpanded: isExpanded,
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.sm,
                right: AppSpacing.sm,
                top: AppSpacing.sm,
                bottom: AppSpacing.sm,
              ),
              child: TaskList(
                tasks: tasks,
                projectId: project.id,
                showEmptyState: false,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showContextMenu(BuildContext context, WidgetRef ref, Offset position) {
    SubcategoryContextMenu.show(
      context,
      position: position,
      onEdit: () {
        ProjectEditModal.showEditSubcategory(context, project, subcategory);
      },
      onDelete: () async {
        final confirmed = await DeleteConfirmationDialog.show(
          context,
          title: 'Delete Subcategory',
          message: 'Are you sure you want to delete "${subcategory.name}"? Tasks will be moved to the project level.',
        );

        if (confirmed == true) {
          ref.read(projectsProvider.notifier).deleteSubcategory(
                project.id,
                subcategory.id,
              );
        }
      },
    );
  }
}
