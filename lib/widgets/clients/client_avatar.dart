import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../models/client.dart';

/// Client avatar with gradient background based on name
class ClientAvatar extends StatelessWidget {
  final Client client;
  final double size;
  final bool showBorder;

  const ClientAvatar({
    super.key,
    required this.client,
    this.size = AppSpacing.clientAvatarSize,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: client.avatarGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: showBorder
            ? Border.all(
                color: AppColors.borderDefault,
                width: 2,
              )
            : null,
      ),
      child: Center(
        child: Text(
          client.initial,
          style: AppTypography.label.copyWith(
            color: Colors.white,
            fontSize: size * 0.35,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Large client avatar for modals
class LargeClientAvatar extends StatelessWidget {
  final Client client;

  const LargeClientAvatar({
    super.key,
    required this.client,
  });

  @override
  Widget build(BuildContext context) {
    return ClientAvatar(
      client: client,
      size: AppSpacing.clientAvatarSizeLarge,
      showBorder: true,
    );
  }
}

/// Client avatar with online indicator
class ClientAvatarWithStatus extends StatelessWidget {
  final Client client;
  final bool isOnline;
  final double size;

  const ClientAvatarWithStatus({
    super.key,
    required this.client,
    this.isOnline = false,
    this.size = AppSpacing.clientAvatarSize,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClientAvatar(
          client: client,
          size: size,
        ),
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.3,
              height: size * 0.3,
              decoration: BoxDecoration(
                color: AppColors.emerald400,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.bgPrimary,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Placeholder avatar for empty client
class PlaceholderAvatar extends StatelessWidget {
  final double size;

  const PlaceholderAvatar({
    super.key,
    this.size = AppSpacing.clientAvatarSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite5,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: AppColors.borderDefault,
        ),
      ),
      child: Icon(
        Icons.person_outline,
        size: size * 0.5,
        color: AppColors.textMuted,
      ),
    );
  }
}

/// Avatar stack for multiple clients
class ClientAvatarStack extends StatelessWidget {
  final List<Client> clients;
  final int maxVisible;
  final double size;
  final double overlap;

  const ClientAvatarStack({
    super.key,
    required this.clients,
    this.maxVisible = 3,
    this.size = 28.0,
    this.overlap = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    final visibleClients = clients.take(maxVisible).toList();
    final hiddenCount = clients.length - maxVisible;

    return SizedBox(
      height: size,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Stacked avatars
          SizedBox(
            width: size + (visibleClients.length - 1) * (size - overlap),
            child: Stack(
              children: List.generate(visibleClients.length, (index) {
                return Positioned(
                  left: index * (size - overlap),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: AppColors.bgPrimary,
                        width: 2,
                      ),
                    ),
                    child: ClientAvatar(
                      client: visibleClients[index],
                      size: size - 4, // Account for border
                    ),
                  ),
                );
              }),
            ),
          ),

          // Hidden count badge
          if (hiddenCount > 0) ...[
            const SizedBox(width: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite10,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                '+$hiddenCount',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
