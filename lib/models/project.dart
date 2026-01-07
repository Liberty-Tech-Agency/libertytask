import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'task.dart';
import 'subcategory.dart';
import '../core/theme/app_colors.dart';

/// Project section type
enum ProjectType {
  standard,  // Regular task list
  clients,   // Special clients section
}

/// Project model representing a task section
class Project extends Equatable {
  final String id;
  final String name;
  final int order;
  final bool isExpanded;
  final ProjectType type;
  final List<Task> tasks;
  final Color color; // Accent color for project header
  final List<Subcategory> subcategories;
  final DateTime createdAt;

  const Project({
    required this.id,
    required this.name,
    required this.order,
    this.isExpanded = false,
    this.type = ProjectType.standard,
    this.tasks = const [],
    this.color = const Color(0xFF64748b), // Default slate
    this.subcategories = const [],
    required this.createdAt,
  });

  /// Create from Supabase JSON (without tasks/subcategories - loaded separately)
  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] as String,
      name: json['name'] as String,
      order: json['order'] as int,
      type: ProjectType.values.firstWhere(
        (e) => e.name == (json['type'] as String? ?? 'standard'),
        orElse: () => ProjectType.standard,
      ),
      color: Color(int.parse((json['color'] as String? ?? 'FF64748b'), radix: 16)),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert to Supabase JSON (for insert/update)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'order': order,
      'type': type.name,
      'color': color.toARGB32().toRadixString(16).toUpperCase(),
    };
  }

  /// Convert to JSON for insert (includes id to match local state)
  Map<String, dynamic> toInsertJson() {
    return {
      'id': id,
      'name': name,
      'order': order,
      'type': type.name,
      'color': color.toARGB32().toRadixString(16).toUpperCase(),
    };
  }

  /// Get header colors derived from the accent color
  ProjectHeaderColors get headerColors => AppColors.generateHeaderColors(color);

  /// Get incomplete tasks sorted by order
  List<Task> get incompleteTasks {
    final incomplete = tasks.where((t) => !t.isCompleted).toList();
    incomplete.sort((a, b) => a.order.compareTo(b.order));
    return incomplete;
  }

  /// Get visible tasks for home mode: first task + all pinned tasks
  List<Task> getVisibleTasks() {
    final incomplete = incompleteTasks;
    if (incomplete.isEmpty) return [];

    final visible = <Task>[];

    // Always add the first task
    visible.add(incomplete.first);

    // Add all pinned tasks (that aren't already the first one)
    for (final task in incomplete.skip(1)) {
      if (task.isPinned) {
        visible.add(task);
      }
    }

    return visible;
  }

  /// Get pinned tasks count
  int get pinnedTasksCount => tasks.where((t) => t.isPinned && !t.isCompleted).length;

  /// Total count of incomplete tasks
  int get incompleteTasksCount => incompleteTasks.length;

  /// Whether the section has any tasks
  bool get hasTasks => tasks.isNotEmpty;

  /// Whether the section has incomplete tasks
  bool get hasIncompleteTasks => incompleteTasks.isNotEmpty;

  /// Whether all tasks are completed
  bool get allTasksCompleted => hasTasks && incompleteTasksCount == 0;

  /// Check if this is the clients section
  bool get isClientsSection => type == ProjectType.clients;

  /// Get tasks at project level (not in any subcategory)
  List<Task> get projectLevelTasks {
    return tasks.where((t) => t.subcategoryId == null).toList();
  }

  /// Get tasks for a specific subcategory
  List<Task> getTasksForSubcategory(String subcategoryId) {
    return tasks.where((t) => t.subcategoryId == subcategoryId).toList();
  }

  /// Get visible tasks for a subcategory (first task + pinned)
  /// Same visibility rule as project-level: only show first task and any pinned tasks
  List<Task> getVisibleTasksForSubcategory(String subcategoryId) {
    final subcategoryTasks = getTasksForSubcategory(subcategoryId)
        .where((t) => !t.isCompleted)
        .toList();
    subcategoryTasks.sort((a, b) => a.order.compareTo(b.order));

    if (subcategoryTasks.isEmpty) return [];

    final visible = <Task>[];

    // Always add the first task
    visible.add(subcategoryTasks.first);

    // Add all pinned tasks (that aren't already the first one)
    for (final task in subcategoryTasks.skip(1)) {
      if (task.isPinned) {
        visible.add(task);
      }
    }

    return visible;
  }

  /// Get visible tasks at project level only (not in any subcategory)
  /// Same visibility rule: first task + pinned tasks
  List<Task> getVisibleProjectLevelTasks() {
    final levelTasks = projectLevelTasks
        .where((t) => !t.isCompleted)
        .toList();
    levelTasks.sort((a, b) => a.order.compareTo(b.order));

    if (levelTasks.isEmpty) return [];

    final visible = <Task>[];

    // Always add the first task
    visible.add(levelTasks.first);

    // Add all pinned tasks (that aren't already the first one)
    for (final task in levelTasks.skip(1)) {
      if (task.isPinned) {
        visible.add(task);
      }
    }

    return visible;
  }

  Project copyWith({
    String? id,
    String? name,
    int? order,
    bool? isExpanded,
    ProjectType? type,
    List<Task>? tasks,
    Color? color,
    List<Subcategory>? subcategories,
    DateTime? createdAt,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      order: order ?? this.order,
      isExpanded: isExpanded ?? this.isExpanded,
      type: type ?? this.type,
      tasks: tasks ?? this.tasks,
      color: color ?? this.color,
      subcategories: subcategories ?? this.subcategories,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, order, isExpanded, type, tasks, color, subcategories, createdAt];
}
