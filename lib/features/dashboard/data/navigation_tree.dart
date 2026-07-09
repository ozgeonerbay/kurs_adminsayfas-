import 'package:flutter/material.dart';

import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';

import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';

import 'package:kurs_yonetim_sistemi/features/dashboard/models/nav_node.dart';



class NavigationTree {

  static AppDataModel? _cachedData;



  static Future<AppDataModel> _getData() async {

    _cachedData ??= await DataService.loadAppData();

    return _cachedData!;

  }



  static Future<List<NavNode>> build() async {

    final data = await _getData();

    return data.navigationTree.nodes.map((node) {

      return NavNode(

        id: node.id,

        title: node.title,

        icon: _getIconForId(node.id),

        isSectionRoot: node.isSectionRoot,

        description: node.description,

        contentKind: _getContentKindForId(node.id),

        children: node.children?.map<NavNode>((child) {

          return NavNode(

            id: child.id,

            title: child.title,

            icon: _getIconForId(child.id),

            description: child.description,

            contentKind: _getContentKindForId(child.id),

          );

        }).toList() ?? [],

      );

    }).toList();

  }



  static Future<NavNode?> findById(String nodeId) async {

    final nodes = await build();

    for (final node in nodes) {

      final found = node.findById(nodeId);

      if (found != null) return found;

    }

    return null;

  }



  static Future<List<NavNode>> breadcrumbPath(String nodeId) async {

    final roots = await build();

    for (final root in roots) {

      final path = _findPath(root, nodeId, []);

      if (path != null) return path;

    }

    return [];

  }



  static List<NavNode>? _findPath(

    NavNode node,

    String targetId,

    List<NavNode> current,

  ) {

    final next = [...current, node];

    if (node.id == targetId) return next;

    for (final child in node.children) {

      final found = _findPath(child, targetId, next);

      if (found != null) return found;

    }

    return null;

  }



  static IconData _getIconForId(String id) {

    switch (id) {

      case 'kurs_yonetimi':

        return Icons.school_outlined;

      case 'mudurler':

        return Icons.supervisor_account_outlined;

      case 'birimler':

        return Icons.business_outlined;

      case 'alt_birimler':

        return Icons.location_city_outlined;

      case 'donem':

        return Icons.date_range_outlined;

      case 'brans':

        return Icons.category_outlined;

      case 'alan':

        return Icons.layers_outlined;

      case 'dersler':

        return Icons.menu_book_outlined;

      case 'kur_filtrelemesi':

        return Icons.filter_alt_outlined;

      case 'filter_cinsiyet':

        return Icons.wc_outlined;

      case 'filter_egitmen':

        return Icons.person_outline;

      case 'filter_kursiyer':

        return Icons.groups_outlined;

      case 'filter_seviye':

        return Icons.stacked_line_chart_outlined;

      case 'filter_sartlar':

        return Icons.rule_outlined;

      case 'kurs_tanimlama':

        return Icons.add_box_outlined;

      case 'sartlar_yonetimi':

        return Icons.rule_folder_outlined;

      case 'siniflar_derslikler':

        return Icons.meeting_room_outlined;

      case 'kurallar':

        return Icons.gavel_outlined;

      case 'aktif_kurslar':

        return Icons.table_chart_outlined;

      case 'kurs_raporlari':

        return Icons.assessment_outlined;

      case 'yeni_kurs':

        return Icons.add_circle_outline;

      default:

        return Icons.folder_outlined;

    }

  }



  static NavContentKind _getContentKindForId(String id) {

    switch (id) {

      case 'mudurler':

        return NavContentKind.mudurler;

      case 'birimler':

        return NavContentKind.birimler;

      case 'alt_birimler':

        return NavContentKind.altBirimler;

      case 'donem':

        return NavContentKind.donem;

      case 'brans':

        return NavContentKind.brans;

      case 'alan':

        return NavContentKind.alan;

      case 'dersler':

        return NavContentKind.dersler;

      case 'filter_cinsiyet':

        return NavContentKind.filterCinsiyet;

      case 'filter_egitmen':

        return NavContentKind.filterEgitmen;

      case 'filter_kursiyer':

        return NavContentKind.filterKursiyer;

      case 'filter_seviye':

        return NavContentKind.filterSeviye;

      case 'filter_sartlar':

        return NavContentKind.filterSartlar;

      case 'siniflar_derslikler':

        return NavContentKind.siniflarDerslikler;

      case 'kurallar':

        return NavContentKind.kurallar;

      case 'aktif_kurslar':

        return NavContentKind.aktifKurslar;

      case 'kurs_raporlari':

        return NavContentKind.kursRaporlari;

      case 'yeni_kurs':

        return NavContentKind.yeniKursOlustur;

      default:

        return NavContentKind.birimler;

    }

  }

}

