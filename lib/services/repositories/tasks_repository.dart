import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/task.dart';
import '../supabase_service.dart';
import 'base_repository.dart';

/// Repository for Task CRUD operations
class TasksRepository extends BaseRepository<Task> {
  TasksRepository({required super.client}) : super(tableName: 'tasks');

  @override
  Task fromJson(Map<String, dynamic> json) => Task.fromJson(json);

  @override
  Map<String, dynamic> toInsertJson(Task item) => item.toInsertJson();

  @override
  Map<String, dynamic> toUpdateJson(Task item) => {
        'title': item.title,
        'is_completed': item.isCompleted,
        'order': item.order,
        'is_pinned': item.isPinned,
        'client_id': item.clientId,
        'subcategory_id': item.subcategoryId,
      };

  @override
  String getId(Task item) => item.id;

  /// Fetch all tasks for a project
  Future<List<Task>> fetchByProject(String projectId) async {
    final response = await client
        .from(tableName)
        .select()
        .eq('project_id', projectId)
        .order('order', ascending: true);

    return (response as List)
        .map((json) => fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetch all tasks for a subcategory
  Future<List<Task>> fetchBySubcategory(String subcategoryId) async {
    final response = await client
        .from(tableName)
        .select()
        .eq('subcategory_id', subcategoryId)
        .order('order', ascending: true);

    return (response as List)
        .map((json) => fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetch all tasks for a client
  Future<List<Task>> fetchByClient(String clientId) async {
    final response = await client
        .from(tableName)
        .select()
        .eq('client_id', clientId)
        .order('order', ascending: true);

    return (response as List)
        .map((json) => fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Toggle task completion status
  Future<Task> toggleCompletion(String taskId) async {
    // First fetch the current task
    final current = await fetchById(taskId);
    if (current == null) {
      throw Exception('Task not found: $taskId');
    }

    // Toggle and update
    final response = await client
        .from(tableName)
        .update({'is_completed': !current.isCompleted})
        .eq('id', taskId)
        .select()
        .single();

    return fromJson(response);
  }

  /// Toggle task pinned status
  Future<Task> togglePinned(String taskId) async {
    final current = await fetchById(taskId);
    if (current == null) {
      throw Exception('Task not found: $taskId');
    }

    final response = await client
        .from(tableName)
        .update({'is_pinned': !current.isPinned})
        .eq('id', taskId)
        .select()
        .single();

    return fromJson(response);
  }

  /// Stream tasks for a specific project (real-time)
  Stream<List<Map<String, dynamic>>> streamByProject(String projectId) {
    return client
        .from(tableName)
        .stream(primaryKey: ['id'])
        .eq('project_id', projectId)
        .order('order', ascending: true);
  }
}

/// Provider for TasksRepository
final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return TasksRepository(client: client);
});
