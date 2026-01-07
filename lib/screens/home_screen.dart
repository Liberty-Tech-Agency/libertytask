import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../providers/projects_provider.dart';
import '../models/project.dart';
import '../widgets/common/app_background.dart';
import '../widgets/common/data_state_wrapper.dart';
import '../widgets/header/app_header.dart';
import '../widgets/sections/project_section.dart';
import '../widgets/tasks/task_list.dart';
import '../widgets/clients/client_item.dart';
import '../widgets/modals/task_detail_modal.dart';
import '../widgets/modals/client_tasks_modal.dart';
import '../widgets/modals/project_edit_modal.dart';

/// Main home screen with all project sections
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsListProvider);

    return Scaffold(
      body: AppBackground(
        showGlowOrbs: true,
        child: SafeArea(
          child: DataStateWrapper(
            child: Column(
              children: [
                // App header with create project button
                AppHeader(
                  onAddProject: () {
                    ProjectEditModal.showCreateProject(context);
                  },
                ),

                // Content with pull-to-refresh
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => ref.read(projectsProvider.notifier).refresh(),
                    color: const Color(0xFF22d3ee), // AppColors.cyan400
                    child: _HomeContent(projects: projects),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Main scrollable content
class _HomeContent extends StatelessWidget {
  final List<Project> projects;

  const _HomeContent({required this.projects});

  @override
  Widget build(BuildContext context) {
    // Show empty state if no projects
    if (projects.isEmpty) {
      return const _EmptyState();
    }

    return ListView.builder(
      padding: EdgeInsets.only(
        top: AppSpacing.contentTopPadding,
        bottom: AppSpacing.bottomPadding,
      ),
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];

        // Clients section is special
        if (project.isClientsSection) {
          return _ClientsSectionWidget(key: ValueKey(project.id));
        }

        // Regular project section
        return _ProjectSectionWidget(
          key: ValueKey(project.id),
          projectId: project.id,
        );
      },
    );
  }
}

/// Empty state when no projects exist
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.3),
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.folder_open_outlined,
                size: 64,
                color: Colors.grey.shade600,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'No projects yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade400,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Create a project to get started',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Regular project section widget
class _ProjectSectionWidget extends ConsumerWidget {
  final String projectId;

  const _ProjectSectionWidget({
    super.key,
    required this.projectId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProjectSection(
      projectId: projectId,
      contentBuilder: (context, project) {
        // For projects with subcategories, only show project-level tasks
        // (subcategory tasks are shown in their own SubcategorySection)
        // Don't show "No tasks yet" since the project has subcategories with their own tasks
        if (project.subcategories.isNotEmpty) {
          final projectLevelTasks = ref.watch(visibleProjectLevelTasksProvider(projectId));
          return TaskList(
            tasks: projectLevelTasks,
            showEmptyState: false,
            onTaskTap: (task) {
              TaskDetailModal.show(context, task);
            },
          );
        }
        // For projects without subcategories, show all visible tasks
        return TaskList(
          projectId: projectId,
          onTaskTap: (task) {
            TaskDetailModal.show(context, task);
          },
        );
      },
    );
  }
}

/// Clients section widget
class _ClientsSectionWidget extends ConsumerWidget {
  const _ClientsSectionWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ClientsSection(
      contentBuilder: (context) {
        return ClientList(
          onClientTap: (client) {
            ClientTasksModal.show(context, client);
          },
        );
      },
    );
  }
}

/// Floating action button for quick add (optional)
class HomeFloatingActionButton extends StatelessWidget {
  final VoidCallback onPressed;

  const HomeFloatingActionButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      child: const Icon(Icons.add),
    );
  }
}
