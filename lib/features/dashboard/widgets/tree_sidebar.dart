import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kurs_yonetim_sistemi/core/theme/app_theme.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/models/nav_node.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/providers/navigation_provider.dart';

class TreeSidebar extends ConsumerWidget {
  final VoidCallback? onItemSelected;

  const TreeSidebar({super.key, this.onItemSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final treeAsync = ref.watch(navigationTreeProvider);
    final nav = ref.watch(navigationProvider);

    return Container(
      width: 280,
      color: AppTheme.sidebarBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SidebarHeader(onClose: onItemSelected),
          const Divider(color: Colors.white12, height: 1),
          Expanded(
            child: treeAsync.when(
              data: (tree) => ListView(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                children: [
                  for (final section in tree)
                    _SectionTile(
                      section: section,
                      nav: nav,
                      onTap: (node) {
                        ref.read(navigationProvider.notifier).onNodeTap(node);
                        if (!node.isSectionRoot) onItemSelected?.call();
                      },
                    ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Center(
                child: Icon(Icons.error_outline, color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarHeader extends StatelessWidget {
  final VoidCallback? onClose;

  const _SidebarHeader({this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 12, 16),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YS OTOMASYON',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Kurs Yönetim Paneli',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close, color: Colors.white54, size: 20),
            ),
        ],
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  final NavNode section;
  final NavigationState nav;
  final ValueChanged<NavNode> onTap;

  const _SectionTile({
    required this.section,
    required this.nav,
    required this.onTap,
  });

  bool get _expanded => nav.expandedSectionIds.contains(section.id);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onTap(section),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_right,
                    color: Colors.white38,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Icon(section.icon, color: Colors.white54, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      section.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_expanded)
          ...section.children.map(
            (child) => _SubItemTile(
              node: child,
              isSelected: nav.selectedNodeId == child.id,
              onTap: () => onTap(child),
            ),
          ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _SubItemTile extends StatelessWidget {
  final NavNode node;
  final bool isSelected;
  final VoidCallback onTap;

  const _SubItemTile({
    required this.node,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 4, bottom: 2),
      child: Material(
        color: isSelected
            ? AppTheme.primary.withValues(alpha: 0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  node.icon,
                  size: 16,
                  color: isSelected ? AppTheme.primary : Colors.white38,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    node.title,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
