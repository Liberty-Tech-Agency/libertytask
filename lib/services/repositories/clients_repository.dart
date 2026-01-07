import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/client.dart';
import '../supabase_service.dart';
import 'base_repository.dart';

/// Repository for Client CRUD operations
class ClientsRepository extends BaseRepository<Client> {
  ClientsRepository({required super.client}) : super(tableName: 'clients');

  @override
  Client fromJson(Map<String, dynamic> json) => Client.fromJson(json);

  @override
  Map<String, dynamic> toInsertJson(Client item) => item.toInsertJson();

  @override
  Map<String, dynamic> toUpdateJson(Client item) => {
        'name': item.name,
        'order': item.order,
        'urgency': item.urgency.value,
      };

  @override
  String getId(Client item) => item.id;

  /// Search clients by name
  Future<List<Client>> searchByName(String query) async {
    final response = await client
        .from(tableName)
        .select()
        .ilike('name', '%$query%')
        .order('order', ascending: true);

    return (response as List)
        .map((json) => fromJson(json as Map<String, dynamic>))
        .toList();
  }
}

/// Provider for ClientsRepository
final clientsRepositoryProvider = Provider<ClientsRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ClientsRepository(client: client);
});
