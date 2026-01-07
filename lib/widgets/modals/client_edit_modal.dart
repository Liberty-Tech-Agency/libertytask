import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../models/client.dart';
import '../../providers/projects_provider.dart';
import 'delete_confirmation.dart';

/// Modal mode for client editing
enum ClientEditMode {
  create,
  edit,
}

/// Modal for creating/editing clients
class ClientEditModal extends ConsumerStatefulWidget {
  final ClientEditMode mode;
  final Client? client;

  const ClientEditModal({
    super.key,
    required this.mode,
    this.client,
  });

  /// Show modal for creating a new client
  static Future<void> showCreate(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ClientEditModal(
        mode: ClientEditMode.create,
      ),
    );
  }

  /// Show modal for editing a client
  static Future<void> showEdit(BuildContext context, Client client) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ClientEditModal(
        mode: ClientEditMode.edit,
        client: client,
      ),
    );
  }

  @override
  ConsumerState<ClientEditModal> createState() => _ClientEditModalState();
}

class _ClientEditModalState extends ConsumerState<ClientEditModal> {
  late TextEditingController _nameController;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.mode == ClientEditMode.edit ? widget.client!.name : '',
    );

    // Focus the text field after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String get _title {
    return widget.mode == ClientEditMode.create ? 'New Client' : 'Edit Client';
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final notifier = ref.read(projectsProvider.notifier);

    if (widget.mode == ClientEditMode.create) {
      notifier.createClient(name);
    } else {
      notifier.updateClient(widget.client!.id, name: name);
    }

    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await DeleteConfirmationDialog.show(
      context,
      title: 'Delete Client',
      message:
          'Are you sure you want to delete "${widget.client!.name}"? Tasks associated with this client will be unlinked.',
    );

    if (confirmed == true && mounted) {
      final notifier = ref.read(projectsProvider.notifier);
      notifier.deleteClient(widget.client!.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      behavior: HitTestBehavior.opaque,
      child: GestureDetector(
        onTap: () {}, // Absorb taps on the sheet itself
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            margin: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.bgSecondary,
              borderRadius: BorderRadius.circular(AppRadius.xxl),
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _title,
                          style: AppTypography.heading3,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                        iconSize: 24,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),

                // Name input
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Name',
                        style: AppTypography.label.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _nameController,
                        focusNode: _focusNode,
                        style: AppTypography.input,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Client name...',
                          hintStyle: AppTypography.placeholder,
                          filled: true,
                          fillColor: AppColors.surfaceWhite5,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: BorderSide(
                              color: AppColors.borderDefault,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: BorderSide(
                              color: AppColors.borderDefault,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            borderSide: BorderSide(
                              color: AppColors.cyan500,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                        ),
                        onSubmitted: (_) => _save(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.xl),

                // Action buttons
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Row(
                    children: [
                      // Delete button (only in edit mode)
                      if (widget.mode == ClientEditMode.edit)
                        TextButton.icon(
                          onPressed: _delete,
                          icon: Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: AppColors.rose400,
                          ),
                          label: Text(
                            'Delete',
                            style: AppTypography.buttonMedium.copyWith(
                              color: AppColors.rose400,
                            ),
                          ),
                        ),

                      const Spacer(),

                      // Cancel button
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          'Cancel',
                          style: AppTypography.buttonMedium.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),

                      const SizedBox(width: AppSpacing.sm),

                      // Save button
                      FilledButton(
                        onPressed: _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.cyan500,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        child: Text(
                          'Save',
                          style: AppTypography.buttonMedium.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(
                  height: MediaQuery.of(context).padding.bottom + AppSpacing.lg,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
