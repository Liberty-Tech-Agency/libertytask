import 'package:equatable/equatable.dart';

/// Task status
enum TaskStatus {
  todo,
  inProgress,
  done;

  String get displayText {
    switch (this) {
      case TaskStatus.todo:
        return 'To Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.done:
        return 'Done';
    }
  }
}

/// Urgency levels for tasks
enum Urgency {
  low(0),
  medium(1),
  high(2);

  const Urgency(this.value);
  final int value;

  /// Get display text for urgency
  String get displayText {
    switch (this) {
      case Urgency.low:
        return 'Low Priority';
      case Urgency.medium:
        return 'Medium Priority';
      case Urgency.high:
        return 'High Priority';
    }
  }

  /// Get icon text (exclamation marks)
  String get iconText {
    switch (this) {
      case Urgency.low:
        return '';
      case Urgency.medium:
        return '!!';
      case Urgency.high:
        return '!!!';
    }
  }
}

/// Subtask model
class Subtask extends Equatable {
  final String id;
  final String taskId;
  final String title;
  final bool isCompleted;
  final int order;
  final DateTime createdAt;

  const Subtask({
    required this.id,
    required this.taskId,
    required this.title,
    this.isCompleted = false,
    required this.order,
    required this.createdAt,
  });

  /// Create from Supabase JSON
  factory Subtask.fromJson(Map<String, dynamic> json) {
    return Subtask(
      id: json['id'] as String,
      taskId: json['task_id'] as String,
      title: json['title'] as String,
      isCompleted: json['is_completed'] as bool? ?? false,
      order: json['order'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert to Supabase JSON (for insert/update)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'task_id': taskId,
      'title': title,
      'is_completed': isCompleted,
      'order': order,
    };
  }

  /// Convert to JSON for insert (includes id to match local state)
  Map<String, dynamic> toInsertJson() {
    return {
      'id': id,
      'task_id': taskId,
      'title': title,
      'is_completed': isCompleted,
      'order': order,
    };
  }

  Subtask copyWith({
    String? id,
    String? taskId,
    String? title,
    bool? isCompleted,
    int? order,
    DateTime? createdAt,
  }) {
    return Subtask(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, taskId, title, isCompleted, order, createdAt];
}

/// Task model
class Task extends Equatable {
  final String id;
  final String projectId;
  final String title;
  final bool isCompleted;
  final int order;
  final bool isPinned; // Pinned tasks always show on home page
  final List<Subtask> subtasks;
  final String? clientId;
  final String? subcategoryId; // Optional subcategory within project
  final DateTime createdAt;

  const Task({
    required this.id,
    required this.projectId,
    required this.title,
    this.isCompleted = false,
    required this.order,
    this.isPinned = false,
    this.subtasks = const [],
    this.clientId,
    this.subcategoryId,
    required this.createdAt,
  });

  /// Create from Supabase JSON (without subtasks - loaded separately)
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      projectId: json['project_id'] as String,
      title: json['title'] as String,
      isCompleted: json['is_completed'] as bool? ?? false,
      order: json['order'] as int,
      isPinned: json['is_pinned'] as bool? ?? false,
      clientId: json['client_id'] as String?,
      subcategoryId: json['subcategory_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert to Supabase JSON (for insert/update)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'project_id': projectId,
      'title': title,
      'is_completed': isCompleted,
      'order': order,
      'is_pinned': isPinned,
      'client_id': clientId,
      'subcategory_id': subcategoryId,
    };
  }

  /// Convert to JSON for insert (includes id to match local state)
  Map<String, dynamic> toInsertJson() {
    return {
      'id': id,
      'project_id': projectId,
      'title': title,
      'is_completed': isCompleted,
      'order': order,
      'is_pinned': isPinned,
      'client_id': clientId,
      'subcategory_id': subcategoryId,
    };
  }

  /// Number of completed subtasks
  int get completedSubtasksCount =>
      subtasks.where((s) => s.isCompleted).length;

  /// Total number of subtasks
  int get totalSubtasksCount => subtasks.length;

  /// Whether all subtasks are completed
  bool get allSubtasksCompleted =>
      subtasks.isEmpty || completedSubtasksCount == totalSubtasksCount;

  /// Whether this task belongs to a client
  bool get hasClient => clientId != null && clientId!.isNotEmpty;

  /// Whether this task belongs to a subcategory
  bool get hasSubcategory => subcategoryId != null && subcategoryId!.isNotEmpty;

  Task copyWith({
    String? id,
    String? projectId,
    String? title,
    bool? isCompleted,
    int? order,
    bool? isPinned,
    List<Subtask>? subtasks,
    String? clientId,
    String? subcategoryId,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      order: order ?? this.order,
      isPinned: isPinned ?? this.isPinned,
      subtasks: subtasks ?? this.subtasks,
      clientId: clientId ?? this.clientId,
      subcategoryId: subcategoryId ?? this.subcategoryId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        projectId,
        title,
        isCompleted,
        order,
        isPinned,
        subtasks,
        clientId,
        subcategoryId,
        createdAt,
      ];
}
