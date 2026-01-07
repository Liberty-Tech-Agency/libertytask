import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/app_animations.dart';
import '../../models/project.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/projects_provider.dart';
import '../../screens/project_planning_screen.dart';
import '../common/context_menu.dart';
import '../common/glassmorphic_container.dart';
import '../modals/project_edit_modal.dart';
import '../modals/delete_confirmation.dart';
import 'section_header.dart';
import 'section_body.dart';
import 'subcategory_section.dart';

/// Standalone project header - completely separate from body
class _ProjectHeader extends StatefulWidget {
  final Project project;
  final bool isExpanded;
  final VoidCallback onToggle;
  final VoidCallback? onPlanTap;
  final Widget? trailing;
  final void Function(Offset position)? onLongPress;

  const _ProjectHeader({
    required this.project,
    required this.isExpanded,
    required this.onToggle,
    this.onPlanTap,
    this.trailing,
    this.onLongPress,
  });

  @override
  State<_ProjectHeader> createState() => _ProjectHeaderState();
}

class _ProjectHeaderState extends State<_ProjectHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDurations.medium,
      vsync: this,
    );

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: AppCurves.standard,
    ));

    if (widget.isExpanded) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_ProjectHeader oldWidget) {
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
    final colors = widget.project.headerColors;

    return GestureDetector(
      onTap: widget.onToggle,
      onLongPressStart: widget.onLongPress != null
          ? (details) => widget.onLongPress!(details.globalPosition)
          : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(AppRadius.xxl),
          border: Border.all(
            color: colors.accent.withAlpha(80),
            width: 1.0,
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            // Chevron
            RotationTransition(
              turns: _rotationAnimation,
              child: Icon(
                Icons.expand_more,
                size: 24.0,
                color: colors.text.withAlpha(180),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            // Title
            Expanded(
              child: Text(
                widget.project.name,
                style: AppTypography.heading3.copyWith(color: colors.text),
              ),
            ),
            // Task count
            if (widget.project.incompleteTasksCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: colors.accent.withAlpha(51),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  widget.project.incompleteTasksCount.toString(),
                  style: AppTypography.caption.copyWith(color: colors.text),
                ),
              ),
            // Plan button
            if (widget.onPlanTap != null) ...[
              const SizedBox(width: AppSpacing.sm),
              GestureDetector(
                onTap: widget.onPlanTap,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.accent.withAlpha(51),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: colors.text.withAlpha(51)),
                  ),
                  child: Icon(
                    Icons.edit_calendar_outlined,
                    size: 16,
                    color: colors.text.withAlpha(180),
                  ),
                ),
              ),
            ],
            if (widget.trailing != null) widget.trailing!,
          ],
        ),
      ),
    );
  }
}

/// Project body - glassmorphic container for content below header
class _ProjectBody extends StatelessWidget {
  final Widget child;

  const _ProjectBody({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: AppColors.borderDefault,
          width: 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl - 1),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24.0, sigmaY: 24.0),
          child: Container(
            color: AppColors.surfaceWhite2,
            padding: const EdgeInsets.only(
              left: AppSpacing.sm,
              right: AppSpacing.sm,
              top: AppSpacing.sm,
              bottom: AppSpacing.md,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Complete project section with header and collapsible body
class ProjectSection extends ConsumerWidget {
  final String projectId;
  final Widget Function(BuildContext context, Project project) contentBuilder;
  final Widget? trailing;

  const ProjectSection({
    super.key,
    required this.projectId,
    required this.contentBuilder,
    this.trailing,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final project = ref.watch(projectProvider(projectId));
    final isExpanded = ref.watch(isSectionExpandedProvider(projectId));

    if (project == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Standalone header with its own rounded corners
          _ProjectHeader(
            project: project,
            isExpanded: isExpanded,
            onToggle: () {
              ref.read(appStateProvider.notifier).toggleSection(projectId);
            },
            onPlanTap: () {
              ProjectPlanningScreen.show(context, projectId);
            },
            trailing: trailing,
            onLongPress: (position) {
              _showContextMenu(context, ref, project, position);
            },
          ),

          // Body appears below header when expanded
          SectionBody(
            isExpanded: isExpanded,
            child: _ProjectBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Project-level content (tasks)
                  contentBuilder(context, project),

                  // Subcategories
                  if (project.subcategories.isNotEmpty)
                    ...project.subcategories.map((subcategory) =>
                      SubcategorySection(
                        project: project,
                        subcategory: subcategory,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showContextMenu(
    BuildContext context,
    WidgetRef ref,
    Project project,
    Offset position,
  ) {
    ProjectContextMenu.show(
      context,
      position: position,
      onEdit: () {
        ProjectEditModal.showEditProject(context, project);
      },
      onAddSubcategory: () {
        ProjectEditModal.showCreateSubcategory(context, project);
      },
      onDelete: () async {
        final confirmed = await DeleteConfirmationDialog.show(
          context,
          title: 'Delete Project',
          message: 'Are you sure you want to delete "${project.name}"? All tasks will be deleted.',
        );

        if (confirmed == true) {
          ref.read(projectsProvider.notifier).deleteProject(project.id);
        }
      },
    );
  }
}

/// Clients section - special section for client list
class ClientsSection extends ConsumerWidget {
  final Widget Function(BuildContext context) contentBuilder;

  const ClientsSection({
    super.key,
    required this.contentBuilder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExpanded = ref.watch(isSectionExpandedProvider('clients'));
    final clients = ref.watch(clientsListProvider);
    // Get the clients project to use its header colors
    final clientsProject = ref.watch(clientsProjectProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Standalone header
          _ClientsHeader(
            isExpanded: isExpanded,
            clientCount: clients.length,
            colors: clientsProject?.headerColors,
            onToggle: () {
              ref.read(appStateProvider.notifier).toggleSection('clients');
            },
          ),

          // Body appears below header when expanded
          SectionBody(
            isExpanded: isExpanded,
            child: _ProjectBody(
              child: contentBuilder(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Standalone clients header
class _ClientsHeader extends StatefulWidget {
  final bool isExpanded;
  final int clientCount;
  final ProjectHeaderColors? colors;
  final VoidCallback onToggle;

  const _ClientsHeader({
    required this.isExpanded,
    required this.clientCount,
    required this.colors,
    required this.onToggle,
  });

  @override
  State<_ClientsHeader> createState() => _ClientsHeaderState();
}

class _ClientsHeaderState extends State<_ClientsHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDurations.medium,
      vsync: this,
    );

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: AppCurves.standard,
    ));

    if (widget.isExpanded) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_ClientsHeader oldWidget) {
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
    final colors = widget.colors;
    final bgColor = colors?.background ?? AppColors.surfaceWhite5;
    final textColor = colors?.text ?? AppColors.textPrimary;
    final accentColor = colors?.accent ?? AppColors.textMuted;

    return GestureDetector(
      onTap: widget.onToggle,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppRadius.xxl),
          border: Border.all(
            color: accentColor.withAlpha(80),
            width: 1.0,
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            // Chevron
            RotationTransition(
              turns: _rotationAnimation,
              child: Icon(
                Icons.expand_more,
                size: 24.0,
                color: textColor.withAlpha(180),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            // Title
            Expanded(
              child: Text(
                'Clients',
                style: AppTypography.heading3.copyWith(color: textColor),
              ),
            ),
            // Client count
            if (widget.clientCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(51),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  widget.clientCount.toString(),
                  style: AppTypography.caption.copyWith(color: textColor),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Generic expandable section
class ExpandableSection extends StatelessWidget {
  final String title;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Widget content;
  final int? itemCount;

  const ExpandableSection({
    super.key,
    required this.title,
    required this.isExpanded,
    required this.onToggle,
    required this.content,
    this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: title,
            isExpanded: isExpanded,
            onToggle: onToggle,
            taskCount: itemCount,
          ),
          SectionBody(
            isExpanded: isExpanded,
            child: Container(
              color: AppColors.surfaceWhite2,
              padding: const EdgeInsets.only(
                left: AppSpacing.sm,
                right: AppSpacing.sm,
                bottom: AppSpacing.md,
              ),
              child: content,
            ),
          ),
        ],
      ),
    );
  }
}
