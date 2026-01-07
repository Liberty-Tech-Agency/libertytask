import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/client.dart';
import '../models/subcategory.dart';
import 'repositories/projects_repository.dart';
import 'repositories/tasks_repository.dart';
import 'repositories/subtasks_repository.dart';
import 'repositories/clients_repository.dart';
import 'repositories/subcategories_repository.dart';

/// Container for all loaded data
class LoadedData {
  final List<Project> projects;
  final List<Client> clients;

  LoadedData({
    required this.projects,
    required this.clients,
  });
}

/// Service for loading all app data from Supabase
///
/// Handles parallel fetching and assembling nested data structures:
/// - Projects with their subcategories
/// - Tasks with their subtasks
/// - Clients
class DataLoaderService {
  final ProjectsRepository projectsRepo;
  final TasksRepository tasksRepo;
  final SubtasksRepository subtasksRepo;
  final ClientsRepository clientsRepo;
  final SubcategoriesRepository subcategoriesRepo;

  DataLoaderService({
    required this.projectsRepo,
    required this.tasksRepo,
    required this.subtasksRepo,
    required this.clientsRepo,
    required this.subcategoriesRepo,
  });

  /// Load all data needed for the app
  ///
  /// Fetches in parallel where possible:
  /// 1. Projects + Clients (parallel)
  /// 2. Subcategories for all projects (parallel)
  /// 3. Tasks for all projects (parallel)
  /// 4. Subtasks for all tasks (parallel)
  Future<LoadedData> loadAllData() async {
    // Step 1: Fetch projects and clients in parallel
    final results = await Future.wait([
      projectsRepo.fetchAll(),
      clientsRepo.fetchAll(),
    ]);

    final projects = results[0] as List<Project>;
    final clients = results[1] as List<Client>;

    if (projects.isEmpty) {
      return LoadedData(projects: projects, clients: clients);
    }

    // Step 2: Fetch subcategories for all projects in parallel
    final subcategoryFutures = projects.map(
      (p) => subcategoriesRepo.fetchByProject(p.id),
    );
    final subcategoryLists = await Future.wait(subcategoryFutures);

    // Map project ID to subcategories
    final subcategoriesByProject = <String, List<Subcategory>>{};
    for (int i = 0; i < projects.length; i++) {
      subcategoriesByProject[projects[i].id] = subcategoryLists[i];
    }

    // Step 3: Fetch tasks for all projects in parallel
    final taskFutures = projects.map(
      (p) => tasksRepo.fetchByProject(p.id),
    );
    final taskLists = await Future.wait(taskFutures);

    // Flatten all tasks for subtask loading
    final allTasks = taskLists.expand((list) => list).toList();

    // Step 4: Fetch subtasks for all tasks in parallel
    List<Task> allTasksWithSubtasks = allTasks;
    if (allTasks.isNotEmpty) {
      allTasksWithSubtasks = await _loadSubtasksForTasks(allTasks);
    }

    // Create a map for quick task lookup by ID
    final tasksById = <String, Task>{
      for (final task in allTasksWithSubtasks) task.id: task,
    };

    // Step 5: Assemble projects with their subcategories and tasks
    final projectsWithData = <Project>[];
    for (int i = 0; i < projects.length; i++) {
      final project = projects[i];
      final subcategories = subcategoriesByProject[project.id] ?? [];

      // Get tasks for this project (with subtasks already loaded)
      final projectTasks = taskLists[i]
          .map((t) => tasksById[t.id] ?? t)
          .toList();

      projectsWithData.add(project.copyWith(
        subcategories: subcategories,
        tasks: projectTasks,
      ));
    }

    return LoadedData(
      projects: projectsWithData,
      clients: clients,
    );
  }

  /// Load subtasks for a list of tasks
  Future<List<Task>> _loadSubtasksForTasks(List<Task> tasks) async {
    if (tasks.isEmpty) return tasks;

    // Parallel fetch subtasks for all tasks
    final subtaskFutures = tasks.map((t) => subtasksRepo.fetchByTask(t.id));
    final subtaskLists = await Future.wait(subtaskFutures);

    return List.generate(tasks.length, (i) {
      return tasks[i].copyWith(subtasks: subtaskLists[i]);
    });
  }

  /// Reload tasks for a specific project
  Future<List<Task>> reloadProjectTasks(String projectId) async {
    final tasks = await tasksRepo.fetchByProject(projectId);
    return _loadSubtasksForTasks(tasks);
  }

  /// Reload subtasks for a specific task
  Future<Task> reloadTaskSubtasks(Task task) async {
    final subtasks = await subtasksRepo.fetchByTask(task.id);
    return task.copyWith(subtasks: subtasks);
  }
}

/// Provider for the data loader service
final dataLoaderServiceProvider = Provider<DataLoaderService>((ref) {
  return DataLoaderService(
    projectsRepo: ref.watch(projectsRepositoryProvider),
    tasksRepo: ref.watch(tasksRepositoryProvider),
    subtasksRepo: ref.watch(subtasksRepositoryProvider),
    clientsRepo: ref.watch(clientsRepositoryProvider),
    subcategoriesRepo: ref.watch(subcategoriesRepositoryProvider),
  );
});
