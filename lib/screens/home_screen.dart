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

/// Main scrollable content - responsive layout
class _HomeContent extends StatelessWidget {
  final List<Project> projects;

  const _HomeContent({required this.projects});

  @override
  Widget build(BuildContext context) {
    // Show empty state if no projects
    if (projects.isEmpty) {
      return const _EmptyState();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnCount = AppBreakpoints.getColumnCount(constraints.maxWidth);

        // Use grid layout for wider screens
        if (columnCount > 1) {
          return _GridLayout(
            projects: projects,
            columnCount: columnCount,
            maxWidth: constraints.maxWidth,
          );
        }

        // Use list layout for mobile
        return _ListLayout(projects: projects);
      },
    );
  }
}

/// List layout for mobile screens
class _ListLayout extends StatelessWidget {
  final List<Project> projects;

  const _ListLayout({required this.projects});

  @override
  Widget build(BuildContext context) {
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

/// Grid layout for tablet/desktop screens
class _GridLayout extends StatelessWidget {
  final List<Project> projects;
  final int columnCount;
  final double maxWidth;

  const _GridLayout({
    required this.projects,
    required this.columnCount,
    required this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate content width with max constraint
    final contentWidth = maxWidth > AppBreakpoints.maxContentWidth
        ? AppBreakpoints.maxContentWidth
        : maxWidth;
    final horizontalPadding = (maxWidth - contentWidth) / 2;

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        top: AppSpacing.contentTopPadding,
        bottom: AppSpacing.bottomPadding,
        left: horizontalPadding + AppSpacing.md,
        right: horizontalPadding + AppSpacing.md,
      ),
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      child: _MasonryGrid(
        projects: projects,
        columnCount: columnCount,
      ),
    );
  }
}

/// Masonry-style grid that distributes items across columns
class _MasonryGrid extends StatelessWidget {
  final List<Project> projects;
  final int columnCount;

  const _MasonryGrid({
    required this.projects,
    required this.columnCount,
  });

  @override
  Widget build(BuildContext context) {
    // Distribute projects across columns
    final columns = List.generate(columnCount, (_) => <Project>[]);

    for (var i = 0; i < projects.length; i++) {
      columns[i % columnCount].add(projects[i]);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var colIndex = 0; colIndex < columnCount; colIndex++) ...[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final project in columns[colIndex])
                  _GridProjectItem(
                    key: ValueKey(project.id),
                    project: project,
                  ),
              ],
            ),
          ),
          if (colIndex < columnCount - 1)
            const SizedBox(width: AppSpacing.md),
        ],
      ],
    );
  }
}

/// Project item wrapper for grid layout
class _GridProjectItem extends ConsumerWidget {
  final Project project;

  const _GridProjectItem({
    super.key,
    required this.project,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Clients section is special
    if (project.isClientsSection) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: _ClientsSectionGridWidget(),
      );
    }

    // Regular project section
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: _ProjectSectionGridWidget(projectId: project.id),
    );
  }
}

/// Project section widget for grid layout
class _ProjectSectionGridWidget extends ConsumerWidget {
  final String projectId;

  const _ProjectSectionGridWidget({required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProjectSection(
      projectId: projectId,
      contentBuilder: (context, project) {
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

/// Clients section widget for grid layout
class _ClientsSectionGridWidget extends ConsumerWidget {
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

/// Regular project section widget (for list layout)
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

/// Clients section widget (for list layout)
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
