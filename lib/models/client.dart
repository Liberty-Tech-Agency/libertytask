import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'task.dart';
import '../core/theme/app_colors.dart';

/// Urgency levels for clients
enum ClientUrgency {
  none(0),    // No urgency indicator
  medium(1),  // Yellow indicator
  high(2);    // Red pulsing indicator

  final int value;
  const ClientUrgency(this.value);

  static ClientUrgency fromValue(int value) {
    return ClientUrgency.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ClientUrgency.none,
    );
  }
}

/// Client model
class Client extends Equatable {
  final String id;
  final String name;
  final int order;
  final ClientUrgency urgency;
  final DateTime createdAt;

  const Client({
    required this.id,
    required this.name,
    required this.order,
    this.urgency = ClientUrgency.none,
    required this.createdAt,
  });

  /// Create from Supabase JSON
  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'] as String,
      name: json['name'] as String,
      order: json['order'] as int,
      urgency: ClientUrgency.fromValue(json['urgency'] as int? ?? 0),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Convert to Supabase JSON (for insert/update)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'order': order,
      'urgency': urgency.value,
    };
  }

  /// Convert to JSON for insert (includes id to match local state)
  Map<String, dynamic> toInsertJson() {
    return {
      'id': id,
      'name': name,
      'order': order,
      'urgency': urgency.value,
    };
  }

  /// Get the first letter of the client name for avatar
  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  /// Get gradient colors based on client name hash
  /// Returns one of three gradient pairs: Cyan, Violet, or Emerald
  LinearGradient get avatarGradient {
    final hash = name.hashCode.abs();
    final index = hash % 3;

    switch (index) {
      case 0:
        return AppColors.cyanGradient;
      case 1:
        return AppColors.violetGradient;
      case 2:
        return AppColors.emeraldGradient;
      default:
        return AppColors.cyanGradient;
    }
  }

  /// Get incomplete task count for a client
  static int getIncompleteTaskCount(List<Task> tasks) {
    return tasks.where((t) => !t.isCompleted).length;
  }

  /// Check if client has any incomplete tasks
  static bool hasIncompleteTasks(List<Task> tasks) {
    return tasks.any((t) => !t.isCompleted);
  }

  Client copyWith({
    String? id,
    String? name,
    int? order,
    ClientUrgency? urgency,
    DateTime? createdAt,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      order: order ?? this.order,
      urgency: urgency ?? this.urgency,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, order, urgency];
}
