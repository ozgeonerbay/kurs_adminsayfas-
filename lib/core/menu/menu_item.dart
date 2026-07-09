import 'package:flutter/material.dart';

enum MenuItemType { flat, expandable, operation }

class MenuItem {
  final String id;
  final String title;
  final IconData icon;
  final MenuItemType type;
  final List<String> children;
  final String description;

  const MenuItem({
    required this.id,
    required this.title,
    required this.icon,
    this.type = MenuItemType.flat,
    this.children = const [],
    this.description = '',
  });

  bool get isExpandable => type == MenuItemType.expandable && children.isNotEmpty;
}

class MenuSection {
  final String? label;
  final List<MenuItem> items;

  const MenuSection({this.label, required this.items});
}
