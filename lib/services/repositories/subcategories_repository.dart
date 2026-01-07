import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/subcategory.dart';
import '../supabase_service.dart';
import 'base_repository.dart';

/// Repository for Subcategory CRUD operations
class SubcategoriesRepository extends BaseRepository<Subcategory> {
  SubcategoriesRepository({required super.client})
      : super(tableName: 'subcategories');

  @override
  Subcategory fromJson(Map<String, dynamic> json) => Subcategory.fromJson(json);

  @override
  Map<String, dynamic> toInsertJson(Subcategory item) => item.toInsertJson();

  @override
  Map<String, dynamic> toUpdateJson(Subcategory item) => {
        'name': item.name,
        'order': item.order,
      };

  @override
  String getId(Subcategory item) => item.id;

  /// Fetch all subcategories for a project
  Future<List<Subcategory>> fetchByProject(String projectId) async {
    final response = await client
        .from(tableName)
        .select()
        .eq('project_id', projectId)
        .order('order', ascending: true);

    return (response as List)
        .map((json) => fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Stream subcategories for a specific project (real-time)
  Stream<List<Map<String, dynamic>>> streamByProject(String projectId) {
    return client
        .from(tableName)
        .stream(primaryKey: ['id'])
        .eq('project_id', projectId)
        .order('order', ascending: true);
  }
}

/// Provider for SubcategoriesRepository
final subcategoriesRepositoryProvider = Provider<SubcategoriesRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SubcategoriesRepository(client: client);
});
