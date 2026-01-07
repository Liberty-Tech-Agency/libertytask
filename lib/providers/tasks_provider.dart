import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import 'projects_provider.dart';

// UUID generator for creating new tasks
const _uuid = Uuid();

// Task operations provider - convenience methods for task manipulation
class TaskOperations {
  final Ref ref;

  TaskOperations(this.ref);

  ProjectsNotifier get _notifier => ref.read(projectsProvider.notifier);

  // Create a new task
  Task createTask({
    required String projectId,
    required String title,
    String? clientId,
    String? subcategoryId,
    List<Subtask>? subtasks,
  }) {
    final project = _notifier.getProject(projectId);
    final order = project?.tasks.length ?? 0;

    final task = Task(
      id: _uuid.v4(),
      projectId: projectId,
      title: title,
      order: order,
      clientId: clientId,
      subcategoryId: subcategoryId,
      subtasks: subtasks ?? [],
      createdAt: DateTime.now(),
    );

    _notifier.addTask(projectId, task);
    return task;
  }

  // Quick add task (minimal info)
  Task quickAddTask({
    required String projectId,
    required String title,
    String? clientId,
    String? subcategoryId,
  }) {
    return createTask(
      projectId: projectId,
      title: title,
      clientId: clientId,
      subcategoryId: subcategoryId,
    );
  }

  // Update task title
  void updateTaskTitle(String projectId, String taskId, String newTitle) {
    final project = _notifier.getProject(projectId);
    if (project != null) {
      final task = project.tasks.firstWhere(
        (t) => t.id == taskId,
        orElse: () => throw Exception('Task not found'),
      );
      _notifier.updateTask(
        projectId,
        task.copyWith(title: newTitle),
      );
    }
  }

  // Toggle task completion
  void toggleTaskCompletion(String projectId, String taskId) {
    _notifier.toggleTaskCompletion(projectId, taskId);
  }

  // Set task completion
  void setTaskCompletion(String projectId, String taskId, bool isCompleted) {
    _notifier.setTaskCompletion(projectId, taskId, isCompleted);
  }

  // Delete task
  void deleteTask(String projectId, String taskId) {
    _notifier.removeTask(projectId, taskId);
  }

  // Add subtask to a task
  Subtask addSubtask(String projectId, String taskId, String title) {
    final project = _notifier.getProject(projectId);
    if (project == null) throw Exception('Project not found');

    final task = project.tasks.firstWhere(
      (t) => t.id == taskId,
      orElse: () => throw Exception('Task not found'),
    );

    final subtask = Subtask(
      id: _uuid.v4(),
      taskId: taskId,
      title: title,
      order: task.subtasks.length,
      createdAt: DateTime.now(),
    );

    final newSubtasks = List<Subtask>.from(task.subtasks)..add(subtask);
    _notifier.updateTask(
      projectId,
      task.copyWith(subtasks: newSubtasks),
    );

    return subtask;
  }

  // Toggle subtask completion
  void toggleSubtaskCompletion(String projectId, String taskId, String subtaskId) {
    _notifier.toggleSubtaskCompletion(projectId, taskId, subtaskId);
  }

  // Delete subtask
  void deleteSubtask(String projectId, String taskId, String subtaskId) {
    final project = _notifier.getProject(projectId);
    if (project == null) return;

    final task = project.tasks.firstWhere(
      (t) => t.id == taskId,
      orElse: () => throw Exception('Task not found'),
    );

    final newSubtasks = task.subtasks.where((s) => s.id != subtaskId).toList();
    _notifier.updateTask(
      projectId,
      task.copyWith(subtasks: newSubtasks),
    );
  }

  // Reorder tasks
  void reorderTasks(String projectId, int oldIndex, int newIndex) {
    _notifier.reorderTasks(projectId, oldIndex, newIndex);
  }

  // Reorder subtasks within a task
  void reorderSubtasks(String projectId, String taskId, int oldIndex, int newIndex) {
    final project = _notifier.getProject(projectId);
    if (project == null) return;

    final task = project.tasks.firstWhere(
      (t) => t.id == taskId,
      orElse: () => throw Exception('Task not found'),
    );

    final subtasks = List<Subtask>.from(task.subtasks);
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final subtask = subtasks.removeAt(oldIndex);
    subtasks.insert(newIndex, subtask);

    // Update order values
    final reorderedSubtasks = subtasks.asMap().entries.map((entry) {
      return entry.value.copyWith(order: entry.key);
    }).toList();

    _notifier.updateTask(
      projectId,
      task.copyWith(subtasks: reorderedSubtasks),
    );
  }
}

// Provider for task operations
final taskOperationsProvider = Provider<TaskOperations>((ref) {
  return TaskOperations(ref);
});

// Get a specific task from any project
final taskProvider = Provider.family<Task?, (String projectId, String taskId)>((ref, ids) {
  final (projectId, taskId) = ids;
  final project = ref.watch(projectProvider(projectId));
  if (project == null) return null;

  try {
    return project.tasks.firstWhere((t) => t.id == taskId);
  } catch (_) {
    return null;
  }
});

// Get subtask count for a task
final subtaskCountProvider = Provider.family<int, (String projectId, String taskId)>((ref, ids) {
  final task = ref.watch(taskProvider(ids));
  return task?.subtasks.length ?? 0;
});

// Get completed subtask count for a task
final completedSubtaskCountProvider = Provider.family<int, (String projectId, String taskId)>((ref, ids) {
  final task = ref.watch(taskProvider(ids));
  return task?.completedSubtasksCount ?? 0;
});

// Check if a task has subtasks
final hasSubtasksProvider = Provider.family<bool, (String projectId, String taskId)>((ref, ids) {
  final task = ref.watch(taskProvider(ids));
  return task?.subtasks.isNotEmpty ?? false;
});
