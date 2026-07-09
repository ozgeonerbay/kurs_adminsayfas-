import 'package:flutter/material.dart';



enum NavContentKind {

  mudurler,

  birimler,

  altBirimler,

  donem,

  brans,

  alan,

  dersler,

  filterCinsiyet,

  filterEgitmen,

  filterKursiyer,

  filterSeviye,

  filterSartlar,

  siniflarDerslikler,

  kurallar,

  aktifKurslar,

  kursRaporlari,

  yeniKursOlustur,

}



class NavNode {

  final String id;

  final String title;

  final IconData icon;

  final String description;

  final List<NavNode> children;

  final bool isSectionRoot;

  final NavContentKind? contentKind;



  const NavNode({

    required this.id,

    required this.title,

    required this.icon,

    this.description = '',

    this.children = const [],

    this.isSectionRoot = false,

    this.contentKind,

  });



  bool get hasChildren => children.isNotEmpty;

  bool get isLeaf => contentKind != null;



  NavNode? findById(String nodeId) {

    if (id == nodeId) return this;

    for (final child in children) {

      final found = child.findById(nodeId);

      if (found != null) return found;

    }

    return null;

  }

}

