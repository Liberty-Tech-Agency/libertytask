import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';

/// Context menu item
class ContextMenuItem {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isDestructive;

  const ContextMenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isDestructive = false,
  });
}

/// Show context menu at position
Future<void> showContextMenu(
  BuildContext context, {
  required Offset position,
  required List<ContextMenuItem> items,
}) {
  return showMenu(
    context: context,
    position: RelativeRect.fromLTRB(
      position.dx,
      position.dy,
      position.dx + 1,
      position.dy + 1,
    ),
    color: AppColors.bgElevated,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      side: BorderSide(color: AppColors.borderDefault),
    ),
    items: items.map((item) {
      return PopupMenuItem(
        onTap: item.onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              size: 18,
              color: item.isDestructive ? AppColors.rose400 : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              item.label,
              style: AppTypography.bodySmall.copyWith(
                color: item.isDestructive ? AppColors.rose400 : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
    }).toList(),
  );
}

/// Section context menu for projects
class ProjectContextMenu {
  static Future<void> show(
    BuildContext context, {
    required Offset position,
    required VoidCallback onEdit,
    required VoidCallback onAddSubcategory,
    required VoidCallback onDelete,
  }) {
    return showContextMenu(
      context,
      position: position,
      items: [
        ContextMenuItem(
          label: 'Edit',
          icon: Icons.edit_outlined,
          onTap: onEdit,
        ),
        ContextMenuItem(
          label: 'Add Subcategory',
          icon: Icons.add,
          onTap: onAddSubcategory,
        ),
        ContextMenuItem(
          label: 'Delete',
          icon: Icons.delete_outline,
          onTap: onDelete,
          isDestructive: true,
        ),
      ],
    );
  }
}

/// Section context menu for subcategories
class SubcategoryContextMenu {
  static Future<void> show(
    BuildContext context, {
    required Offset position,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return showContextMenu(
      context,
      position: position,
      items: [
        ContextMenuItem(
          label: 'Edit',
          icon: Icons.edit_outlined,
          onTap: onEdit,
        ),
        ContextMenuItem(
          label: 'Delete',
          icon: Icons.delete_outline,
          onTap: onDelete,
          isDestructive: true,
        ),
      ],
    );
  }
}
