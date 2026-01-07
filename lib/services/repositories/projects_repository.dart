import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/project.dart';
import '../../models/subcategory.dart';
import '../supabase_service.dart';
import 'base_repository.dart';

/// Repository for Project CRUD operations
class ProjectsRepository extends BaseRepository<Project> {
  ProjectsRepository({required super.client}) : super(tableName: 'projects');

  @override
  Project fromJson(Map<String, dynamic> json) => Project.fromJson(json);

  @override
  Map<String, dynamic> toInsertJson(Project item) => item.toInsertJson();

  @override
  Map<String, dynamic> toUpdateJson(Project item) => {
        'name': item.name,
        'order': item.order,
        'type': item.type.name,
        'color': item.color.toARGB32().toRadixString(16).toUpperCase(),
      };

  @override
  String getId(Project item) => item.id;

  /// Fetch all projects with their subcategories (but not tasks)
  Future<List<Project>> fetchAllWithSubcategories() async {
    final projectsResponse = await client
        .from(tableName)
        .select()
        .order('order', ascending: true);

    final subcategoriesResponse = await client
        .from('subcategories')
        .select()
        .order('order', ascending: true);

    final subcategoriesByProject = <String, List<Subcategory>>{};
    for (final sub in subcategoriesResponse as List) {
      final subcategory = Subcategory.fromJson(sub as Map<String, dynamic>);
      subcategoriesByProject.putIfAbsent(subcategory.projectId, () => []);
      subcategoriesByProject[subcategory.projectId]!.add(subcategory);
    }

    return (projectsResponse as List).map((json) {
      final project = Project.fromJson(json as Map<String, dynamic>);
      final subs = subcategoriesByProject[project.id] ?? [];
      return project.copyWith(subcategories: subs);
    }).toList();
  }
}

/// Provider for ProjectsRepository
final projectsRepositoryProvider = Provider<ProjectsRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ProjectsRepository(client: client);
});
