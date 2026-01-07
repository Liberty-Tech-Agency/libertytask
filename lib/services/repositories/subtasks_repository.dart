import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/task.dart';
import '../supabase_service.dart';
import 'base_repository.dart';

/// Repository for Subtask CRUD operations
class SubtasksRepository extends BaseRepository<Subtask> {
  SubtasksRepository({required super.client}) : super(tableName: 'subtasks');

  @override
  Subtask fromJson(Map<String, dynamic> json) => Subtask.fromJson(json);

  @override
  Map<String, dynamic> toInsertJson(Subtask item) => item.toInsertJson();

  @override
  Map<String, dynamic> toUpdateJson(Subtask item) => {
        'title': item.title,
        'is_completed': item.isCompleted,
        'order': item.order,
      };

  @override
  String getId(Subtask item) => item.id;

  /// Fetch all subtasks for a task
  Future<List<Subtask>> fetchByTask(String taskId) async {
    final response = await client
        .from(tableName)
        .select()
        .eq('task_id', taskId)
        .order('order', ascending: true);

    return (response as List)
        .map((json) => fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Toggle subtask completion status
  Future<Subtask> toggleCompletion(String subtaskId) async {
    final current = await fetchById(subtaskId);
    if (current == null) {
      throw Exception('Subtask not found: $subtaskId');
    }

    final response = await client
        .from(tableName)
        .update({'is_completed': !current.isCompleted})
        .eq('id', subtaskId)
        .select()
        .single();

    return fromJson(response);
  }

  /// Stream subtasks for a specific task (real-time)
  Stream<List<Map<String, dynamic>>> streamByTask(String taskId) {
    return client
        .from(tableName)
        .stream(primaryKey: ['id'])
        .eq('task_id', taskId)
        .order('order', ascending: true);
  }
}

/// Provider for SubtasksRepository
final subtasksRepositoryProvider = Provider<SubtasksRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SubtasksRepository(client: client);
});
