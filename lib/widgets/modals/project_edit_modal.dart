import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_constants.dart';
import '../../models/project.dart';
import '../../models/subcategory.dart';
import '../../providers/projects_provider.dart';
import '../common/color_picker.dart';
import 'delete_confirmation.dart';

/// Modal mode for project/subcategory editing
enum ProjectEditMode {
  createProject,
  editProject,
  createSubcategory,
  editSubcategory,
}

/// Modal for creating/editing projects and subcategories
class ProjectEditModal extends ConsumerStatefulWidget {
  final ProjectEditMode mode;
  final Project? project; // For edit modes or creating subcategory
  final Subcategory? subcategory; // For editing subcategory

  const ProjectEditModal({
    super.key,
    required this.mode,
    this.project,
    this.subcategory,
  });

  /// Show modal for creating a new project
  static Future<void> showCreateProject(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ProjectEditModal(
        mode: ProjectEditMode.createProject,
      ),
    );
  }

  /// Show modal for editing a project
  static Future<void> showEditProject(BuildContext context, Project project) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProjectEditModal(
        mode: ProjectEditMode.editProject,
        project: project,
      ),
    );
  }

  /// Show modal for creating a subcategory
  static Future<void> showCreateSubcategory(BuildContext context, Project project) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProjectEditModal(
        mode: ProjectEditMode.createSubcategory,
        project: project,
      ),
    );
  }

  /// Show modal for editing a subcategory
  static Future<void> showEditSubcategory(
    BuildContext context,
    Project project,
    Subcategory subcategory,
  ) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ProjectEditModal(
        mode: ProjectEditMode.editSubcategory,
        project: project,
        subcategory: subcategory,
      ),
    );
  }

  @override
  ConsumerState<ProjectEditModal> createState() => _ProjectEditModalState();
}

class _ProjectEditModalState extends ConsumerState<ProjectEditModal> {
  late TextEditingController _nameController;
  late Color _selectedColor;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    // Initialize based on mode
    switch (widget.mode) {
      case ProjectEditMode.createProject:
        _nameController = TextEditingController();
        _selectedColor = AppColors.colorPalette.first;
        break;
      case ProjectEditMode.editProject:
        _nameController = TextEditingController(text: widget.project!.name);
        _selectedColor = widget.project!.color;
        break;
      case ProjectEditMode.createSubcategory:
        _nameController = TextEditingController();
        _selectedColor = widget.project!.color; // Not used but initialized
        break;
      case ProjectEditMode.editSubcategory:
        _nameController = TextEditingController(text: widget.subcategory!.name);
        _selectedColor = widget.project!.color; // Not used but initialized
        break;
    }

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
    switch (widget.mode) {
      case ProjectEditMode.createProject:
        return 'New Project';
      case ProjectEditMode.editProject:
        return 'Edit Project';
      case ProjectEditMode.createSubcategory:
        return 'New Subcategory';
      case ProjectEditMode.editSubcategory:
        return 'Edit Subcategory';
    }
  }

  bool get _showColorPicker {
    return widget.mode == ProjectEditMode.createProject ||
        widget.mode == ProjectEditMode.editProject;
  }

  bool get _showDeleteButton {
    return widget.mode == ProjectEditMode.editProject ||
        widget.mode == ProjectEditMode.editSubcategory;
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final notifier = ref.read(projectsProvider.notifier);

    switch (widget.mode) {
      case ProjectEditMode.createProject:
        notifier.createProject(name, _selectedColor);
        break;
      case ProjectEditMode.editProject:
        notifier.updateProjectDetails(
          widget.project!.id,
          name: name,
          color: _selectedColor,
        );
        break;
      case ProjectEditMode.createSubcategory:
        notifier.createSubcategory(widget.project!.id, name);
        break;
      case ProjectEditMode.editSubcategory:
        notifier.updateSubcategory(
          widget.project!.id,
          widget.subcategory!.id,
          name: name,
        );
        break;
    }

    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final confirmed = await DeleteConfirmationDialog.show(
      context,
      title: widget.mode == ProjectEditMode.editProject
          ? 'Delete Project'
          : 'Delete Subcategory',
      message: widget.mode == ProjectEditMode.editProject
          ? 'Are you sure you want to delete "${widget.project!.name}"? All tasks will be lost.'
          : 'Are you sure you want to delete "${widget.subcategory!.name}"? Tasks will be moved to the project level.',
    );

    if (confirmed == true && mounted) {
      final notifier = ref.read(projectsProvider.notifier);

      if (widget.mode == ProjectEditMode.editProject) {
        notifier.deleteProject(widget.project!.id);
      } else {
        notifier.deleteSubcategory(widget.project!.id, widget.subcategory!.id);
      }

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
                          hintText: widget.mode == ProjectEditMode.createProject ||
                                  widget.mode == ProjectEditMode.editProject
                              ? 'Project name...'
                              : 'Subcategory name...',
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

                // Color picker (only for projects)
                if (_showColorPicker) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Color',
                          style: AppTypography.label.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ColorPicker(
                          selectedColor: _selectedColor,
                          onColorSelected: (color) {
                            setState(() {
                              _selectedColor = color;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.xl),

                // Action buttons
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Row(
                    children: [
                      // Delete button
                      if (_showDeleteButton)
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
