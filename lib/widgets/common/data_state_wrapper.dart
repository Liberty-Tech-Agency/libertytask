import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/projects_provider.dart';
import '../../providers/data_state.dart';

/// Wrapper widget that handles loading and error states for data
///
/// Shows:
/// - Loading spinner on initial load (when no data exists)
/// - Error screen with retry button on load failure
/// - Inline error banner for background errors (when data exists)
/// - Child content when data is loaded
class DataStateWrapper extends ConsumerWidget {
  final Widget child;
  final Widget? loadingWidget;
  final Widget Function(String error, VoidCallback onRetry)? errorBuilder;

  const DataStateWrapper({
    super.key,
    required this.child,
    this.loadingWidget,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(projectsProvider);

    // Show loading indicator on initial load only (when no data exists)
    if (state.status == DataStatus.loading && state.projects.isEmpty) {
      return loadingWidget ?? const _DefaultLoadingWidget();
    }

    // Show error with retry option (when no data exists)
    if (state.status == DataStatus.error && state.projects.isEmpty) {
      void onRetry() => ref.read(projectsProvider.notifier).loadData();
      return errorBuilder?.call(state.errorMessage ?? 'Unknown error', onRetry) ??
          _DefaultErrorWidget(
            error: state.errorMessage ?? 'Failed to load data',
            onRetry: onRetry,
          );
    }

    // Show content (possibly with inline error banner for background errors)
    return Column(
      children: [
        // Show error banner if there's an error message but we have data
        if (state.errorMessage != null && state.projects.isNotEmpty)
          _ErrorBanner(
            message: state.errorMessage!,
            onDismiss: () {
              // Error will auto-dismiss after 5 seconds in the notifier
            },
          ),
        Expanded(child: child),
      ],
    );
  }
}

/// Default loading widget
class _DefaultLoadingWidget extends StatelessWidget {
  const _DefaultLoadingWidget();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: AppColors.cyan400,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Loading...',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Default error widget with retry button
class _DefaultErrorWidget extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _DefaultErrorWidget({
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 64,
              color: AppColors.rose400,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Failed to load data',
              style: AppTypography.heading2.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              error,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cyan400,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.md,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inline error banner for background errors
class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onDismiss;

  const _ErrorBanner({
    required this.message,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.rose400.withAlpha(26), // 10% opacity
        border: Border(
          bottom: BorderSide(
            color: AppColors.rose400.withAlpha(51), // 20% opacity
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            size: 18,
            color: AppColors.rose400,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.rose400,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onDismiss != null)
            IconButton(
              onPressed: onDismiss,
              icon: Icon(
                Icons.close,
                size: 18,
                color: AppColors.rose400,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }
}
