import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/client.dart';
import '../models/subcategory.dart';
import '../services/supabase_service.dart';
import '../services/data_loader_service.dart';
import '../services/repositories/projects_repository.dart';
import '../services/repositories/tasks_repository.dart';
import '../services/repositories/subtasks_repository.dart';
import '../services/repositories/subcategories_repository.dart';
import '../services/repositories/clients_repository.dart';
import 'data_state.dart';

const _uuid = Uuid();

// ============== Projects State ==============

class ProjectsState {
  final List<Project> projects;
  final List<Client> clients;
  final DataStatus status;
  final String? errorMessage;
  final DateTime? lastSyncedAt;

  const ProjectsState({
    required this.projects,
    required this.clients,
    this.status = DataStatus.initial,
    this.errorMessage,
    this.lastSyncedAt,
  });

  bool get isLoading => status == DataStatus.loading;
  bool get hasError => status == DataStatus.error;
  bool get isLoaded => status == DataStatus.loaded;

  ProjectsState copyWith({
    List<Project>? projects,
    List<Client>? clients,
    DataStatus? status,
    String? errorMessage,
    DateTime? lastSyncedAt,
  }) {
    return ProjectsState(
      projects: projects ?? this.projects,
      clients: clients ?? this.clients,
      status: status ?? this.status,
      errorMessage: errorMessage,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}

// ============== Projects Notifier ==============

class ProjectsNotifier extends StateNotifier<ProjectsState> {
  final Ref _ref;

  ProjectsNotifier(this._ref)
      : super(const ProjectsState(
          projects: [],
          clients: [],
          status: DataStatus.initial,
        )) {
    _initialize();
  }

  // Repository getters
  ProjectsRepository get _projectsRepo => _ref.read(projectsRepositoryProvider);
  TasksRepository get _tasksRepo => _ref.read(tasksRepositoryProvider);
  SubtasksRepository get _subtasksRepo => _ref.read(subtasksRepositoryProvider);
  SubcategoriesRepository get _subcategoriesRepo =>
      _ref.read(subcategoriesRepositoryProvider);
  ClientsRepository get _clientsRepo => _ref.read(clientsRepositoryProvider);
  DataLoaderService get _dataLoader => _ref.read(dataLoaderServiceProvider);

  // ============== Initialization ==============

  Future<void> _initialize() async {
    await loadData();
  }

  /// Load all data from Supabase
  Future<void> loadData() async {
    state = state.copyWith(status: DataStatus.loading, errorMessage: null);

    try {
      final data = await _dataLoader.loadAllData();
      state = state.copyWith(
        projects: data.projects,
        clients: data.clients,
        status: DataStatus.loaded,
        lastSyncedAt: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        status: DataStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  /// Refresh data (pull to refresh)
  Future<void> refresh() async {
    await loadData();
  }

  // ============== Helper Methods ==============

  void _notifyError(String message) {
    state = state.copyWith(errorMessage: message);
    // Clear error after delay
    Future.delayed(const Duration(seconds: 5), () {
      if (state.errorMessage == message) {
        state = state.copyWith(errorMessage: null);
      }
    });
  }

  // ============== Read Operations ==============

  Project? getProject(String projectId) {
    try {
      return state.projects.firstWhere((p) => p.id == projectId);
    } catch (_) {
      return null;
    }
  }

  Client? getClient(String clientId) {
    try {
      return state.clients.firstWhere((c) => c.id == clientId);
    } catch (_) {
      return null;
    }
  }

  List<Task> getTasksForClient(String clientId) {
    final allTasks = <Task>[];
    for (final project in state.projects) {
      allTasks.addAll(project.tasks.where((t) => t.clientId == clientId));
    }
    return allTasks;
  }

  List<Task> getAllClientTasks() {
    final allTasks = <Task>[];
    for (final project in state.projects) {
      allTasks.addAll(project.tasks.where((t) => t.hasClient));
    }
    return allTasks;
  }

  Subcategory? getSubcategory(String projectId, String subcategoryId) {
    final project = getProject(projectId);
    if (project != null) {
      try {
        return project.subcategories.firstWhere((s) => s.id == subcategoryId);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  // ============== Local State Updates ==============

  void _updateProjectLocally(Project updatedProject) {
    final index = state.projects.indexWhere((p) => p.id == updatedProject.id);
    if (index != -1) {
      final newProjects = List<Project>.from(state.projects);
      newProjects[index] = updatedProject;
      state = state.copyWith(projects: newProjects);
    }
  }

  void _updateTaskLocally(String projectId, Task updatedTask) {
    final project = getProject(projectId);
    if (project == null) return;

    final taskIndex = project.tasks.indexWhere((t) => t.id == updatedTask.id);
    if (taskIndex == -1) return;

    final newTasks = List<Task>.from(project.tasks);
    newTasks[taskIndex] = updatedTask;
    _updateProjectLocally(project.copyWith(tasks: newTasks));
  }

  // ============== Project CRUD (Optimistic) ==============

  Future<void> updateProject(Project updatedProject) async {
    final previousState = state;
    _updateProjectLocally(updatedProject);

    if (SupabaseService.isInitialized) {
      try {
        await _projectsRepo.update(updatedProject);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to update project: $e');
      }
    }
  }

  Future<void> createProject(String name, Color color) async {
    final previousState = state;

    final newProject = Project(
      id: _uuid.v4(),
      name: name,
      order: state.projects.length,
      color: color,
      isExpanded: true,
      createdAt: DateTime.now(),
    );

    state = state.copyWith(projects: [...state.projects, newProject]);

    if (SupabaseService.isInitialized) {
      try {
        await _projectsRepo.insert(newProject);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to create project: $e');
      }
    }
  }

  Future<void> updateProjectDetails(String projectId,
      {String? name, Color? color}) async {
    final project = getProject(projectId);
    if (project == null) return;

    await updateProject(project.copyWith(
      name: name ?? project.name,
      color: color ?? project.color,
    ));
  }

  Future<void> deleteProject(String projectId) async {
    final previousState = state;

    final newProjects =
        state.projects.where((p) => p.id != projectId).toList();
    final reorderedProjects = newProjects.asMap().entries.map((entry) {
      return entry.value.copyWith(order: entry.key);
    }).toList();
    state = state.copyWith(projects: reorderedProjects);

    if (SupabaseService.isInitialized) {
      try {
        await _projectsRepo.delete(projectId);
        await _projectsRepo.updateOrder(reorderedProjects);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to delete project: $e');
      }
    }
  }

  // ============== Task CRUD (Optimistic) ==============

  Future<void> addTask(String projectId, Task task) async {
    final project = getProject(projectId);
    if (project == null) return;

    final previousState = state;
    final newTasks = List<Task>.from(project.tasks)..add(task);
    _updateProjectLocally(project.copyWith(tasks: newTasks));

    if (SupabaseService.isInitialized) {
      try {
        await _tasksRepo.insert(task);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to add task: $e');
      }
    }
  }

  Future<void> removeTask(String projectId, String taskId) async {
    final project = getProject(projectId);
    if (project == null) return;

    final previousState = state;
    final newTasks = project.tasks.where((t) => t.id != taskId).toList();
    _updateProjectLocally(project.copyWith(tasks: newTasks));

    if (SupabaseService.isInitialized) {
      try {
        await _tasksRepo.delete(taskId);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to delete task: $e');
      }
    }
  }

  Future<void> updateTask(String projectId, Task updatedTask) async {
    final previousState = state;
    _updateTaskLocally(projectId, updatedTask);

    if (SupabaseService.isInitialized) {
      try {
        await _tasksRepo.update(updatedTask);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to update task: $e');
      }
    }
  }

  void updateProjectTasks(String projectId, List<Task> tasks) {
    final project = getProject(projectId);
    if (project != null) {
      _updateProjectLocally(project.copyWith(tasks: tasks));
    }
  }

  Future<void> toggleTaskCompletion(String projectId, String taskId) async {
    final project = getProject(projectId);
    if (project == null) return;

    final taskIndex = project.tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) return;

    final task = project.tasks[taskIndex];

    // If task is being completed, delete it instead of marking as complete
    if (!task.isCompleted) {
      await removeTask(projectId, taskId);
    } else {
      // If task was already completed (shouldn't happen with new behavior),
      // mark it as incomplete
      final updatedTask = task.copyWith(isCompleted: false);
      await updateTask(projectId, updatedTask);
    }
  }

  Future<void> setTaskCompletion(
      String projectId, String taskId, bool isCompleted) async {
    final project = getProject(projectId);
    if (project == null) return;

    final taskIndex = project.tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) return;

    // If marking as completed, delete the task
    if (isCompleted) {
      await removeTask(projectId, taskId);
    } else {
      final task = project.tasks[taskIndex];
      final updatedTask = task.copyWith(isCompleted: false);
      await updateTask(projectId, updatedTask);
    }
  }

  Future<void> toggleTaskPinned(String projectId, String taskId) async {
    final project = getProject(projectId);
    if (project == null) return;

    final taskIndex = project.tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) return;

    final task = project.tasks[taskIndex];
    final updatedTask = task.copyWith(isPinned: !task.isPinned);
    await updateTask(projectId, updatedTask);
  }

  Future<void> addTaskToSubcategory(
      String projectId, String subcategoryId, String title) async {
    final project = getProject(projectId);
    if (project == null) return;

    final newTask = Task(
      id: _uuid.v4(),
      projectId: projectId,
      title: title,
      order: project.tasks.length,
      subcategoryId: subcategoryId,
      createdAt: DateTime.now(),
    );
    await addTask(projectId, newTask);
  }

  Future<void> moveTaskToSubcategory(
      String projectId, String taskId, String? subcategoryId) async {
    final project = getProject(projectId);
    if (project == null) return;

    final taskIndex = project.tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) return;

    final task = project.tasks[taskIndex];
    final updatedTask = task.copyWith(subcategoryId: subcategoryId);
    await updateTask(projectId, updatedTask);
  }

  // ============== Subtask CRUD (Optimistic) ==============

  Future<void> toggleSubtaskCompletion(
      String projectId, String taskId, String subtaskId) async {
    final project = getProject(projectId);
    if (project == null) return;

    final taskIndex = project.tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) return;

    final task = project.tasks[taskIndex];
    final subtaskIndex = task.subtasks.indexWhere((s) => s.id == subtaskId);
    if (subtaskIndex == -1) return;

    final subtask = task.subtasks[subtaskIndex];
    final previousState = state;

    // Optimistic update
    final newSubtasks = List<Subtask>.from(task.subtasks);
    newSubtasks[subtaskIndex] = subtask.copyWith(
      isCompleted: !subtask.isCompleted,
    );
    final updatedTask = task.copyWith(subtasks: newSubtasks);
    _updateTaskLocally(projectId, updatedTask);

    if (SupabaseService.isInitialized) {
      try {
        await _subtasksRepo.toggleCompletion(subtaskId);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to update subtask: $e');
      }
    }
  }

  // ============== Subcategory CRUD (Optimistic) ==============

  Future<void> createSubcategory(String projectId, String name) async {
    final project = getProject(projectId);
    if (project == null) return;

    final previousState = state;
    final newSubcategory = Subcategory(
      id: _uuid.v4(),
      projectId: projectId,
      name: name,
      order: project.subcategories.length,
      createdAt: DateTime.now(),
    );

    _updateProjectLocally(project.copyWith(
      subcategories: [...project.subcategories, newSubcategory],
    ));

    if (SupabaseService.isInitialized) {
      try {
        await _subcategoriesRepo.insert(newSubcategory);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to create subcategory: $e');
      }
    }
  }

  Future<void> updateSubcategory(String projectId, String subcategoryId,
      {String? name}) async {
    final project = getProject(projectId);
    if (project == null) return;

    final index =
        project.subcategories.indexWhere((s) => s.id == subcategoryId);
    if (index == -1) return;

    final previousState = state;
    final subcategory = project.subcategories[index];
    final newSubcategories = List<Subcategory>.from(project.subcategories);
    final updatedSubcategory = subcategory.copyWith(
      name: name ?? subcategory.name,
    );
    newSubcategories[index] = updatedSubcategory;

    _updateProjectLocally(project.copyWith(subcategories: newSubcategories));

    if (SupabaseService.isInitialized) {
      try {
        await _subcategoriesRepo.update(updatedSubcategory);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to update subcategory: $e');
      }
    }
  }

  Future<void> deleteSubcategory(String projectId, String subcategoryId) async {
    final project = getProject(projectId);
    if (project == null) return;

    final previousState = state;

    // Move tasks from subcategory to project level
    final updatedTasks = project.tasks.map((task) {
      if (task.subcategoryId == subcategoryId) {
        return task.copyWith(subcategoryId: null);
      }
      return task;
    }).toList();

    // Remove subcategory and reorder
    final newSubcategories = project.subcategories
        .where((s) => s.id != subcategoryId)
        .toList();
    final reorderedSubcategories =
        newSubcategories.asMap().entries.map((entry) {
      return entry.value.copyWith(order: entry.key);
    }).toList();

    _updateProjectLocally(project.copyWith(
      tasks: updatedTasks,
      subcategories: reorderedSubcategories,
    ));

    if (SupabaseService.isInitialized) {
      try {
        // Update tasks to remove subcategory association
        for (final task in updatedTasks.where((t) =>
            project.tasks.any((pt) =>
                pt.id == t.id && pt.subcategoryId == subcategoryId))) {
          await _tasksRepo.update(task);
        }
        await _subcategoriesRepo.delete(subcategoryId);
        await _subcategoriesRepo.updateOrder(reorderedSubcategories);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to delete subcategory: $e');
      }
    }
  }

  // ============== Client CRUD (Optimistic) ==============

  Future<void> createClient(String name) async {
    final previousState = state;

    final newClient = Client(
      id: _uuid.v4(),
      name: name,
      order: state.clients.length,
      createdAt: DateTime.now(),
    );

    state = state.copyWith(clients: [...state.clients, newClient]);

    if (SupabaseService.isInitialized) {
      try {
        await _clientsRepo.insert(newClient);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to create client: $e');
      }
    }
  }

  Future<void> updateClient(String clientId, {String? name, ClientUrgency? urgency}) async {
    final client = getClient(clientId);
    if (client == null) return;

    final previousState = state;
    final updatedClient = client.copyWith(
      name: name ?? client.name,
      urgency: urgency ?? client.urgency,
    );

    final index = state.clients.indexWhere((c) => c.id == clientId);
    if (index == -1) return;

    final newClients = List<Client>.from(state.clients);
    newClients[index] = updatedClient;
    state = state.copyWith(clients: newClients);

    if (SupabaseService.isInitialized) {
      try {
        await _clientsRepo.update(updatedClient);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to update client: $e');
      }
    }
  }

  Future<void> deleteClient(String clientId) async {
    final previousState = state;

    // Remove client from list and reorder
    final newClients = state.clients.where((c) => c.id != clientId).toList();
    final reorderedClients = newClients.asMap().entries.map((entry) {
      return entry.value.copyWith(order: entry.key);
    }).toList();

    // Also remove client association from tasks
    final updatedProjects = state.projects.map((project) {
      final updatedTasks = project.tasks.map((task) {
        if (task.clientId == clientId) {
          return task.copyWith(clientId: null);
        }
        return task;
      }).toList();
      return project.copyWith(tasks: updatedTasks);
    }).toList();

    state = state.copyWith(
      clients: reorderedClients,
      projects: updatedProjects,
    );

    if (SupabaseService.isInitialized) {
      try {
        // Update tasks that were associated with this client
        for (final project in previousState.projects) {
          for (final task in project.tasks.where((t) => t.clientId == clientId)) {
            await _tasksRepo.update(task.copyWith(clientId: null));
          }
        }
        await _clientsRepo.delete(clientId);
        await _clientsRepo.updateOrder(reorderedClients);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to delete client: $e');
      }
    }
  }

  Future<void> reorderClients(int oldIndex, int newIndex) async {
    final previousState = state;
    final clients = List<Client>.from(state.clients);

    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final client = clients.removeAt(oldIndex);
    clients.insert(newIndex, client);

    final reorderedClients = clients.asMap().entries.map((entry) {
      return entry.value.copyWith(order: entry.key);
    }).toList();

    state = state.copyWith(clients: reorderedClients);

    if (SupabaseService.isInitialized) {
      try {
        await _clientsRepo.updateOrder(reorderedClients);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to reorder clients: $e');
      }
    }
  }

  // ============== Reorder Operations (Optimistic) ==============

  Future<void> reorderTasks(
      String projectId, int oldIndex, int newIndex) async {
    final project = getProject(projectId);
    if (project == null) return;

    final previousState = state;
    final tasks = List<Task>.from(project.tasks);
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final task = tasks.removeAt(oldIndex);
    tasks.insert(newIndex, task);

    final reorderedTasks = tasks.asMap().entries.map((entry) {
      return entry.value.copyWith(order: entry.key);
    }).toList();

    _updateProjectLocally(project.copyWith(tasks: reorderedTasks));

    if (SupabaseService.isInitialized) {
      try {
        await _tasksRepo.updateOrder(reorderedTasks);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to reorder tasks: $e');
      }
    }
  }

  Future<void> reorderTasksInGroup(
      String projectId, String? subcategoryId, int oldIndex, int newIndex) async {
    final project = getProject(projectId);
    if (project == null) return;

    List<Task> groupTasks;
    if (subcategoryId == null) {
      groupTasks = project.tasks
          .where((t) => t.subcategoryId == null && !t.isCompleted)
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order));
    } else {
      groupTasks = project.tasks
          .where((t) => t.subcategoryId == subcategoryId && !t.isCompleted)
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order));
    }

    if (oldIndex < 0 || oldIndex >= groupTasks.length) return;
    if (newIndex < 0 || newIndex >= groupTasks.length) return;

    final previousState = state;
    final task = groupTasks.removeAt(oldIndex);
    groupTasks.insert(newIndex, task);

    final orderMap = <String, int>{};
    for (int i = 0; i < groupTasks.length; i++) {
      orderMap[groupTasks[i].id] = i;
    }

    final updatedTasks = project.tasks.map((t) {
      if (orderMap.containsKey(t.id)) {
        return t.copyWith(order: orderMap[t.id]!);
      }
      return t;
    }).toList();

    _updateProjectLocally(project.copyWith(tasks: updatedTasks));

    if (SupabaseService.isInitialized) {
      try {
        final tasksToUpdate = updatedTasks
            .where((t) => orderMap.containsKey(t.id))
            .toList();
        await _tasksRepo.updateOrder(tasksToUpdate);
      } catch (e) {
        state = previousState;
        _notifyError('Failed to reorder tasks: $e');
      }
    }
  }
}

// ============== Providers ==============

final projectsProvider =
    StateNotifierProvider<ProjectsNotifier, ProjectsState>((ref) {
  return ProjectsNotifier(ref);
});

// Convenience providers
final projectsListProvider = Provider<List<Project>>((ref) {
  return ref.watch(projectsProvider).projects;
});

final clientsListProvider = Provider<List<Client>>((ref) {
  return ref.watch(projectsProvider).clients;
});

// Get the "clients" type project (used for client tasks)
final clientsProjectProvider = Provider<Project?>((ref) {
  final projects = ref.watch(projectsListProvider);
  try {
    return projects.firstWhere((p) => p.type == ProjectType.clients);
  } catch (_) {
    return null;
  }
});

// Status providers
final isLoadingProvider = Provider<bool>((ref) {
  return ref.watch(projectsProvider).isLoading;
});

final errorMessageProvider = Provider<String?>((ref) {
  return ref.watch(projectsProvider).errorMessage;
});

final isDataLoadedProvider = Provider<bool>((ref) {
  return ref.watch(projectsProvider).isLoaded;
});

// Get a specific project
final projectProvider = Provider.family<Project?, String>((ref, projectId) {
  final projects = ref.watch(projectsListProvider);
  try {
    return projects.firstWhere((p) => p.id == projectId);
  } catch (_) {
    return null;
  }
});

// Get a specific client
final clientProvider = Provider.family<Client?, String>((ref, clientId) {
  final clients = ref.watch(clientsListProvider);
  try {
    return clients.firstWhere((c) => c.id == clientId);
  } catch (_) {
    return null;
  }
});

// Get visible tasks for a project (first task + pinned tasks)
final visibleTasksProvider =
    Provider.family<List<Task>, String>((ref, projectId) {
  final project = ref.watch(projectProvider(projectId));
  if (project == null) return [];
  return project.getVisibleTasks();
});

// Get all incomplete tasks for a project (for planning mode screen)
final allIncompleteTasksProvider =
    Provider.family<List<Task>, String>((ref, projectId) {
  final project = ref.watch(projectProvider(projectId));
  if (project == null) return [];
  return project.incompleteTasks;
});

// Get tasks for a client (watches projects state for reactivity)
final clientTasksProvider =
    Provider.family<List<Task>, String>((ref, clientId) {
  final projects = ref.watch(projectsListProvider);
  final allTasks = <Task>[];
  for (final project in projects) {
    allTasks.addAll(project.tasks.where((t) => t.clientId == clientId));
  }
  return allTasks;
});

// Get incomplete task count for a project
final incompleteTaskCountProvider =
    Provider.family<int, String>((ref, projectId) {
  final project = ref.watch(projectProvider(projectId));
  return project?.incompleteTasksCount ?? 0;
});

// ============== Subcategory Providers ==============

// Get subcategories for a project
final subcategoriesForProjectProvider =
    Provider.family<List<Subcategory>, String>((ref, projectId) {
  final project = ref.watch(projectProvider(projectId));
  if (project == null) return [];
  final subcategories = List<Subcategory>.from(project.subcategories);
  subcategories.sort((a, b) => a.order.compareTo(b.order));
  return subcategories;
});

// Get a specific subcategory
final subcategoryProvider =
    Provider.family<Subcategory?, (String, String)>((ref, params) {
  final (projectId, subcategoryId) = params;
  final project = ref.watch(projectProvider(projectId));
  if (project == null) return null;
  try {
    return project.subcategories.firstWhere((s) => s.id == subcategoryId);
  } catch (_) {
    return null;
  }
});

// Get project-level tasks (tasks without subcategoryId)
final projectLevelTasksProvider =
    Provider.family<List<Task>, String>((ref, projectId) {
  final project = ref.watch(projectProvider(projectId));
  if (project == null) return [];
  return project.projectLevelTasks.where((t) => !t.isCompleted).toList()
    ..sort((a, b) => a.order.compareTo(b.order));
});

// Get tasks for a specific subcategory
final subcategoryTasksProvider =
    Provider.family<List<Task>, (String, String)>((ref, params) {
  final (projectId, subcategoryId) = params;
  final project = ref.watch(projectProvider(projectId));
  if (project == null) return [];
  return project
      .getTasksForSubcategory(subcategoryId)
      .where((t) => !t.isCompleted)
      .toList()
    ..sort((a, b) => a.order.compareTo(b.order));
});

// Get incomplete task count for a subcategory
final subcategoryTaskCountProvider =
    Provider.family<int, (String, String)>((ref, params) {
  final tasks = ref.watch(subcategoryTasksProvider(params));
  return tasks.length;
});

// ============== Visible Tasks Providers (for Home Screen) ==============

// Get visible tasks for a subcategory (first task + pinned)
final visibleSubcategoryTasksProvider =
    Provider.family<List<Task>, (String, String)>((ref, params) {
  final (projectId, subcategoryId) = params;
  final project = ref.watch(projectProvider(projectId));
  if (project == null) return [];
  return project.getVisibleTasksForSubcategory(subcategoryId);
});

// Get visible tasks at project level only (first task + pinned)
final visibleProjectLevelTasksProvider =
    Provider.family<List<Task>, String>((ref, projectId) {
  final project = ref.watch(projectProvider(projectId));
  if (project == null) return [];
  return project.getVisibleProjectLevelTasks();
});

// Get all section IDs (projects + subcategories + clients)
final allSectionIdsProvider = Provider<Set<String>>((ref) {
  final projects = ref.watch(projectsListProvider);
  final sectionIds = <String>{};

  // Add 'clients' section
  sectionIds.add('clients');

  for (final project in projects) {
    // Add project ID
    sectionIds.add(project.id);

    // Add subcategory IDs
    for (final subcategory in project.subcategories) {
      sectionIds.add('subcategory:${subcategory.id}');
    }
  }

  return sectionIds;
});
