import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_animations.dart';
import '../../models/client.dart';
import '../../providers/projects_provider.dart';
import '../modals/client_edit_modal.dart';

/// Client item row with name and urgency indicator
class ClientItem extends ConsumerWidget {
  final String clientId;
  final VoidCallback? onTap;

  const ClientItem({
    super.key,
    required this.clientId,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the client from provider for reactive updates
    final client = ref.watch(clientProvider(clientId));
    if (client == null) return const SizedBox.shrink();

    // Tasks are deleted on completion, so all tasks in the list are active
    final tasks = ref.watch(clientTasksProvider(clientId));

    return _ClientItemContent(
      client: client,
      taskCount: tasks.length,
      urgency: client.urgency,
      onTap: onTap,
      onLongPress: () => ClientEditModal.showEdit(context, client),
    );
  }
}

class _ClientItemContent extends StatefulWidget {
  final Client client;
  final int taskCount;
  final ClientUrgency urgency;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const _ClientItemContent({
    required this.client,
    required this.taskCount,
    required this.urgency,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<_ClientItemContent> createState() => _ClientItemContentState();
}

class _ClientItemContentState extends State<_ClientItemContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  bool get _shouldAnimate => widget.urgency == ClientUrgency.high;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: AppDurations.urgencyPulse,
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (_shouldAnimate) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(_ClientItemContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.urgency != oldWidget.urgency) {
      if (_shouldAnimate) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Widget _buildUrgencyIndicator() {
    switch (widget.urgency) {
      case ClientUrgency.high:
        // Red pulsing indicator
        return AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            final scale = 1.0 + (_pulseAnimation.value * 0.3);
            return Transform.scale(
              scale: scale,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.rose400,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.roseGlow.withAlpha(
                        ((0.5 + (_pulseAnimation.value * 0.5)) * 255).round(),
                      ),
                      blurRadius: 12 + (_pulseAnimation.value * 10),
                      spreadRadius: 2 + (_pulseAnimation.value * 3),
                    ),
                    BoxShadow(
                      color: AppColors.rose400.withAlpha(
                        ((0.6 + (_pulseAnimation.value * 0.4)) * 255).round(),
                      ),
                      blurRadius: 4,
                      spreadRadius: 0,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      case ClientUrgency.medium:
        // Amber static indicator
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.amber400,
            boxShadow: [
              BoxShadow(
                color: AppColors.amber400.withAlpha(100),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        );
      case ClientUrgency.none:
        // Gray static indicator
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surfaceWhite10,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.clientItemHeight,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite2,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          splashColor: AppColors.surfaceWhite10,
          highlightColor: AppColors.surfaceWhite5,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
            ),
            child: Row(
              children: [
                // Client name
                Expanded(
                  child: Text(
                    widget.client.name,
                    style: AppTypography.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Task count
                if (widget.taskCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: Text(
                      '${widget.taskCount}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),

                // Urgency indicator
                _buildUrgencyIndicator(),

                const SizedBox(width: AppSpacing.sm),

                // Chevron
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Client list for the Clients section
class ClientList extends ConsumerWidget {
  final void Function(Client client)? onClientTap;

  const ClientList({
    super.key,
    this.onClientTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clients = ref.watch(clientsListProvider);

    return Column(
      children: [
        // Client items
        ...clients.map((client) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: ClientItem(
              clientId: client.id,
              onTap: onClientTap != null ? () => onClientTap!(client) : null,
            ),
          );
        }),

        // Add client button
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: _AddClientButton(
            onTap: () => ClientEditModal.showCreate(context),
          ),
        ),
      ],
    );
  }
}

/// Add client button
class _AddClientButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddClientButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSpacing.clientItemHeight,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite2,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColors.borderDefault,
          style: BorderStyle.solid,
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
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Add client',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMuted,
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
