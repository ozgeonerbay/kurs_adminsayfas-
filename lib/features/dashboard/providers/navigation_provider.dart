import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/data/navigation_tree.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/models/nav_node.dart';

class NavigationState {
  final Set<String> expandedSectionIds;
  final String selectedNodeId;

  const NavigationState({
    this.expandedSectionIds = const {'kurs_yonetimi'},
    this.selectedNodeId = 'brans',
  });

  NavigationState copyWith({
    Set<String>? expandedSectionIds,
    String? selectedNodeId,
  }) {
    return NavigationState(
      expandedSectionIds: expandedSectionIds ?? this.expandedSectionIds,
      selectedNodeId: selectedNodeId ?? this.selectedNodeId,
    );
  }
}

class NavigationNotifier extends StateNotifier<NavigationState> {
  NavigationNotifier() : super(const NavigationState());

  Future<void> onNodeTap(NavNode node) async {
    if (node.isSectionRoot) {
      final expanded = Set<String>.from(state.expandedSectionIds);
      if (expanded.contains(node.id)) {
        expanded.remove(node.id);
      } else {
        expanded.add(node.id);
      }
      state = state.copyWith(expandedSectionIds: expanded);
      return;
    }

    final expanded = Set<String>.from(state.expandedSectionIds);
    final roots = await NavigationTree.build();
    for (final root in roots) {
      if (root.findById(node.id) != null) {
        expanded.add(root.id);
      }
    }

    state = state.copyWith(
      expandedSectionIds: expanded,
      selectedNodeId: node.id,
    );
  }
}

final navigationTreeProvider = FutureProvider<List<NavNode>>(
  (ref) => NavigationTree.build(),
);

final navigationProvider =
    StateNotifierProvider<NavigationNotifier, NavigationState>(
  (ref) => NavigationNotifier(),
);

final selectedNodeProvider = FutureProvider<NavNode?>((ref) async {
  final nav = ref.watch(navigationProvider);
  return NavigationTree.findById(nav.selectedNodeId);
});

final breadcrumbProvider = FutureProvider<List<NavNode>>((ref) async {
  final nodeId = ref.watch(navigationProvider).selectedNodeId;
  return NavigationTree.breadcrumbPath(nodeId);
});
