import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/projects_provider.dart';

/// Main app header
class AppHeader extends ConsumerWidget {
  final VoidCallback? onAddProject;

  const AppHeader({
    super.key,
    this.onAddProject,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allSectionIds = ref.watch(allSectionIdsProvider);
    final expandedSections = ref.watch(expandedSectionsProvider);
    // Show "Collapse" only when all sections are expanded
    final areAllExpanded = allSectionIds.isNotEmpty &&
        allSectionIds.every((id) => expandedSections.contains(id));

    return Container(
      height: AppSpacing.headerHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          // App title
          Text(
            'Liberty Task',
            style: AppTypography.heading1,
          ),

          const Spacer(),

          // Expand/Collapse all button
          GestureDetector(
            onTap: () {
              if (areAllExpanded) {
                // If all are expanded, collapse all
                ref.read(appStateProvider.notifier).collapseAll();
              } else {
                // Otherwise, expand all (even if some are already expanded)
                ref.read(appStateProvider.notifier).expandAll(allSectionIds);
              }
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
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
                    areAllExpanded ? Icons.unfold_less : Icons.unfold_more,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    areAllExpanded ? 'Collapse' : 'Expand',
                    style: AppTypography.buttonSmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: AppSpacing.sm),

          // Add project button
          if (onAddProject != null)
            GestureDetector(
              onTap: onAddProject,
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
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
                      color: AppColors.cyan400,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'Project',
                      style: AppTypography.buttonSmall.copyWith(
                        color: AppColors.cyan400,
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
}

/// Compact header variant for modals
class ModalHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onClose;
  final List<Widget>? actions;

  const ModalHeader({
    super.key,
    required this.title,
    this.onClose,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          // Title
          Expanded(
            child: Text(
              title,
              style: AppTypography.heading2,
            ),
          ),

          // Actions
          if (actions != null) ...actions!,

          // Close button
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close),
              iconSize: 24,
              color: AppColors.textMuted,
              padding: const EdgeInsets.all(AppSpacing.xs),
              constraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 40,
              ),
            ),
        ],
      ),
    );
  }
}
