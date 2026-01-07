import 'package:flutter_riverpod/flutter_riverpod.dart';

// App State - Expanded sections management
class AppState {
  final Set<String> expandedSectionIds;

  const AppState({
    this.expandedSectionIds = const {},
  });

  AppState copyWith({
    Set<String>? expandedSectionIds,
  }) {
    return AppState(
      expandedSectionIds: expandedSectionIds ?? this.expandedSectionIds,
    );
  }
}

class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier() : super(const AppState(
    // Default expanded sections
    expandedSectionIds: {'liberty-tech', 'clients'},
  ));

  void toggleSection(String sectionId) {
    final current = Set<String>.from(state.expandedSectionIds);
    if (current.contains(sectionId)) {
      current.remove(sectionId);
    } else {
      current.add(sectionId);
    }
    state = state.copyWith(expandedSectionIds: current);
  }

  void expandSection(String sectionId) {
    if (!state.expandedSectionIds.contains(sectionId)) {
      final current = Set<String>.from(state.expandedSectionIds);
      current.add(sectionId);
      state = state.copyWith(expandedSectionIds: current);
    }
  }

  void collapseSection(String sectionId) {
    if (state.expandedSectionIds.contains(sectionId)) {
      final current = Set<String>.from(state.expandedSectionIds);
      current.remove(sectionId);
      state = state.copyWith(expandedSectionIds: current);
    }
  }

  bool isSectionExpanded(String sectionId) {
    return state.expandedSectionIds.contains(sectionId);
  }
}

// Providers
final appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier();
});

// Convenience providers
final expandedSectionsProvider = Provider<Set<String>>((ref) {
  return ref.watch(appStateProvider).expandedSectionIds;
});

// Check if a specific section is expanded
final isSectionExpandedProvider = Provider.family<bool, String>((ref, sectionId) {
  return ref.watch(appStateProvider).expandedSectionIds.contains(sectionId);
});
