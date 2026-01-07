import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../models/client.dart';
import '../../providers/projects_provider.dart';
import '../clients/client_avatar.dart';
import '../tasks/task_item.dart';
import '../tasks/quick_add_input.dart';
import 'task_detail_modal.dart';
import 'client_edit_modal.dart';

/// Client tasks bottom sheet modal
class ClientTasksModal extends ConsumerWidget {
  final Client client;

  const ClientTasksModal({
    super.key,
    required this.client,
  });

  static Future<void> show(BuildContext context, Client client) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ClientTasksModal(client: client),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            return _ClientTasksContent(
              clientId: client.id,
              scrollController: scrollController,
            );
          },
        ),
      ),
    );
  }
}

class _ClientTasksContent extends ConsumerWidget {
  final String clientId;
  final ScrollController scrollController;

  const _ClientTasksContent({
    required this.clientId,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the client from provider to get reactive updates
    final client = ref.watch(clientProvider(clientId));
    if (client == null) return const SizedBox.shrink();

    // Watch tasks from provider for reactive updates
    final tasks = ref.watch(clientTasksProvider(clientId));
    final clientsProject = ref.watch(clientsProjectProvider);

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

          // Client header with urgency selector
          _ClientHeader(
            client: client,
            taskCount: tasks.length,
            onUrgencyChanged: (urgency) {
              ref.read(projectsProvider.notifier).updateClient(
                client.id,
                urgency: urgency,
              );
            },
            onEditTap: () {
              Navigator.of(context).pop();
              ClientEditModal.showEdit(context, client);
            },
          ),

          // Content
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.modalPaddingH,
              ),
              children: [
                const SizedBox(height: AppSpacing.md),

                // Quick add input (only show if clients project exists)
                if (clientsProject != null)
                  QuickAddInput(
                    projectId: clientsProject.id,
                    clientId: client.id,
                    placeholder: 'Add task for ${client.name}...',
                  ),

                const SizedBox(height: AppSpacing.lg),

                // Tasks list
                if (tasks.isNotEmpty) ...[
                  _SectionLabel(
                    label: 'Tasks',
                    count: tasks.length,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...tasks.map((task) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: TaskItem(
                          task: task,
                          onTap: () => TaskDetailModal.show(context, task),
                        ),
                      )),
                ],

                // Empty state
                if (tasks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xxl,
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.task_outlined,
                            size: 48,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'No tasks for ${client.name}',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Add a task above to get started',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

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

/// Client header with avatar, name, and urgency selector
class _ClientHeader extends StatelessWidget {
  final Client client;
  final int taskCount;
  final void Function(ClientUrgency) onUrgencyChanged;
  final VoidCallback onEditTap;

  const _ClientHeader({
    required this.client,
    required this.taskCount,
    required this.onUrgencyChanged,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.modalPaddingH,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar
              LargeClientAvatar(client: client),

              const SizedBox(width: AppSpacing.md),

              // Name and task count
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name,
                      style: AppTypography.heading2,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$taskCount active task${taskCount != 1 ? 's' : ''}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),

              // Edit button
              IconButton(
                onPressed: onEditTap,
                icon: const Icon(Icons.edit_outlined),
                iconSize: 20,
                color: AppColors.textMuted,
              ),

              // Close button
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
                iconSize: 24,
                color: AppColors.textMuted,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.md),

          // Urgency selector
          _UrgencySelector(
            currentUrgency: client.urgency,
            onChanged: onUrgencyChanged,
          ),
        ],
      ),
    );
  }
}

/// Urgency level selector
class _UrgencySelector extends StatelessWidget {
  final ClientUrgency currentUrgency;
  final void Function(ClientUrgency) onChanged;

  const _UrgencySelector({
    required this.currentUrgency,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite5,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          _UrgencyOption(
            label: 'None',
            urgency: ClientUrgency.none,
            isSelected: currentUrgency == ClientUrgency.none,
            onTap: () => onChanged(ClientUrgency.none),
          ),
          const SizedBox(width: AppSpacing.xs),
          _UrgencyOption(
            label: 'Medium',
            urgency: ClientUrgency.medium,
            isSelected: currentUrgency == ClientUrgency.medium,
            onTap: () => onChanged(ClientUrgency.medium),
          ),
          const SizedBox(width: AppSpacing.xs),
          _UrgencyOption(
            label: 'High',
            urgency: ClientUrgency.high,
            isSelected: currentUrgency == ClientUrgency.high,
            onTap: () => onChanged(ClientUrgency.high),
          ),
        ],
      ),
    );
  }
}

/// Single urgency option button
class _UrgencyOption extends StatelessWidget {
  final String label;
  final ClientUrgency urgency;
  final bool isSelected;
  final VoidCallback onTap;

  const _UrgencyOption({
    required this.label,
    required this.urgency,
    required this.isSelected,
    required this.onTap,
  });

  Color get _indicatorColor {
    switch (urgency) {
      case ClientUrgency.none:
        return AppColors.slate500;
      case ClientUrgency.medium:
        return AppColors.amber400;
      case ClientUrgency.high:
        return AppColors.rose400;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.surfaceWhite10 : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _indicatorColor,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: isSelected ? AppColors.textPrimary : AppColors.textMuted,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section label with count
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
