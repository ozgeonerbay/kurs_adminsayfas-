import 'package:flutter/material.dart';
import 'package:kurs_yonetim_sistemi/core/menu/menu_config.dart';
import 'package:kurs_yonetim_sistemi/core/menu/menu_item.dart';
import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';
import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';

class AppSidebar extends StatelessWidget {
  final String activeTitle;
  final ValueChanged<String> onItemSelected;

  const AppSidebar({
    super.key,
    required this.activeTitle,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppDataModel>(
      future: DataService.loadAppData(),
      builder: (context, snapshot) {
        final appBarTitle = snapshot.hasData
            ? snapshot.data!.uiTexts.dashboardShell.appBarTitle
            : 'YS OTOMASYON';

        return FutureBuilder<List<MenuSection>>(
          future: MenuConfig.getSections(),
          builder: (context, sectionsSnapshot) {
            if (sectionsSnapshot.connectionState == ConnectionState.waiting) {
              return Container(
                width: 280,
                color: const Color(0xFF0F172A),
                child: const Center(child: CircularProgressIndicator()),
              );
            }

            if (sectionsSnapshot.hasError) {
              return Container(
                width: 280,
                color: const Color(0xFF0F172A),
                child: const Center(
                  child: Icon(Icons.error_outline, color: Colors.red),
                ),
              );
            }

            final sections = sectionsSnapshot.data!;

            return Container(
              width: 280,
              color: const Color(0xFF0F172A),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appBarTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Kurs Yönetim Modülü',
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: Colors.white12, height: 1),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      children: [
                        for (final section in sections) ...[
                          if (section.label != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 8,
                              ),
                              child: Text(
                                section.label!,
                                style: const TextStyle(
                                  color: Colors.white30,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          for (final item in section.items)
                            if (item.isExpandable)
                              _ExpandableMenuSection(
                                item: item,
                                activeTitle: activeTitle,
                                onItemSelected: onItemSelected,
                              )
                            else
                              _SidebarMenuLink(
                                title: item.title,
                                icon: item.icon,
                                isSelected: activeTitle == item.title,
                                onTap: () => onItemSelected(item.title),
                              ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ExpandableMenuSection extends StatefulWidget {
  final MenuItem item;
  final String activeTitle;
  final ValueChanged<String> onItemSelected;

  const _ExpandableMenuSection({
    required this.item,
    required this.activeTitle,
    required this.onItemSelected,
  });

  @override
  State<_ExpandableMenuSection> createState() => _ExpandableMenuSectionState();
}

class _ExpandableMenuSectionState extends State<_ExpandableMenuSection> {
  List<String> children = [];

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    final loadedChildren = await MenuConfig.childrenFor(widget.item.id);
    if (mounted) {
      setState(() {
        children = loadedChildren;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: Icon(widget.item.icon, color: Colors.white30, size: 20),
        title: Text(
          widget.item.title,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        iconColor: Colors.blue,
        collapsedIconColor: Colors.white30,
        initiallyExpanded: children.contains(widget.activeTitle),
        children: children
            .map(
              (child) => _SidebarSubLink(
                title: child,
                isSelected: widget.activeTitle == child,
                onTap: () => widget.onItemSelected(child),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _SidebarMenuLink extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarMenuLink({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue.withValues(alpha: 0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          icon,
          color: isSelected ? Colors.blue : Colors.white30,
          size: 18,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.blue : Colors.white70,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

class _SidebarSubLink extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarSubLink({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 40, right: 12, top: 2, bottom: 2),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: ListTile(
        dense: true,
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.blue : Colors.white54,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        trailing: isSelected
            ? const Icon(Icons.arrow_right, color: Colors.blue, size: 16)
            : null,
        onTap: onTap,
      ),
    );
  }
}
