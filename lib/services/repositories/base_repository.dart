import 'package:supabase_flutter/supabase_flutter.dart';

/// Exception thrown by repository operations
class RepositoryException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  RepositoryException(
    this.message, {
    this.code,
    this.originalError,
  });

  @override
  String toString() => 'RepositoryException: $message${code != null ? ' (code: $code)' : ''}';
}

/// Base repository class with common Supabase operations
abstract class BaseRepository<T> {
  final SupabaseClient client;
  final String tableName;

  BaseRepository({
    required this.client,
    required this.tableName,
  });

  /// Convert JSON to model - must be implemented by subclasses
  T fromJson(Map<String, dynamic> json);

  /// Convert model to JSON for insert - must be implemented by subclasses
  Map<String, dynamic> toInsertJson(T item);

  /// Convert model to JSON for update - must be implemented by subclasses
  Map<String, dynamic> toUpdateJson(T item);

  /// Get the ID from a model - must be implemented by subclasses
  String getId(T item);

  /// Wrap database operations with error handling
  Future<R> safeExecute<R>(Future<R> Function() operation) async {
    try {
      return await operation();
    } on PostgrestException catch (e) {
      throw RepositoryException(
        e.message,
        code: e.code,
        originalError: e,
      );
    } on AuthException catch (e) {
      throw RepositoryException(
        e.message,
        code: e.statusCode,
        originalError: e,
      );
    } catch (e) {
      throw RepositoryException(
        'Database operation failed: ${e.toString()}',
        originalError: e,
      );
    }
  }

  /// Fetch all items ordered by 'order' column
  Future<List<T>> fetchAll() async {
    final response = await client
        .from(tableName)
        .select()
        .order('order', ascending: true);

    return (response as List)
        .map((json) => fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetch a single item by ID
  Future<T?> fetchById(String id) async {
    final response = await client
        .from(tableName)
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return fromJson(response);
  }

  /// Insert a new item
  Future<T> insert(T item) async {
    final response = await client
        .from(tableName)
        .insert(toInsertJson(item))
        .select()
        .single();

    return fromJson(response);
  }

  /// Update an existing item
  Future<T> update(T item) async {
    final response = await client
        .from(tableName)
        .update(toUpdateJson(item))
        .eq('id', getId(item))
        .select()
        .single();

    return fromJson(response);
  }

  /// Delete an item by ID
  Future<void> delete(String id) async {
    await client.from(tableName).delete().eq('id', id);
  }

  /// Update the order of multiple items
  Future<void> updateOrder(List<T> items) async {
    // Use a transaction-like approach with multiple updates
    for (int i = 0; i < items.length; i++) {
      await client
          .from(tableName)
          .update({'order': i})
          .eq('id', getId(items[i]));
    }
  }

  /// Stream changes to the table (real-time)
  Stream<List<Map<String, dynamic>>> streamAll() {
    return client
        .from(tableName)
        .stream(primaryKey: ['id'])
        .order('order', ascending: true);
  }
}
