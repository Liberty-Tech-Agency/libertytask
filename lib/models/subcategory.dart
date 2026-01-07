import 'package:equatable/equatable.dart';

/// Subcategory model for grouping tasks within a project
class Subcategory extends Equatable {
  final String id;
  final String projectId;
  final String name;
  final int order;
  final DateTime createdAt;

  const Subcategory({
    required this.id,
    required this.projectId,
    required this.name,
    required this.order,
    required this.createdAt,
  });

  /// Create from Supabase JSON
  factory Subcategory.fromJson(Map<String, dynamic> json) {
    return Subcategory(
      id: json['id'] as String,
      projectId: json['project_id'] as String,
      name: json['name'] as String,
      order: json['order'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert to Supabase JSON (for insert/update)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'project_id': projectId,
      'name': name,
      'order': order,
    };
  }

  /// Convert to JSON for insert (includes id to match local state)
  Map<String, dynamic> toInsertJson() {
    return {
      'id': id,
      'project_id': projectId,
      'name': name,
      'order': order,
    };
  }

  Subcategory copyWith({
    String? id,
    String? projectId,
    String? name,
    int? order,
    DateTime? createdAt,
  }) {
    return Subcategory(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, projectId, name, order, createdAt];
}
