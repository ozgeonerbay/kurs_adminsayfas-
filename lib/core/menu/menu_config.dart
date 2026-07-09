import 'package:flutter/material.dart';
import 'package:kurs_yonetim_sistemi/core/menu/menu_item.dart';
import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';
import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';
import 'package:kurs_yonetim_sistemi/core/services/local_storage_service.dart';

class MenuConfig {
  static const String kursTanimlama = 'kurs_tanimlama';
  static const String kurFiltreleme = 'kur_filtreleme';

  static AppDataModel? _cachedData;

  static Future<AppDataModel> _getData() async {
    _cachedData ??= await DataService.loadAppData();
    return _cachedData!;
  }

  static Future<List<MenuSection>> getSections() async {
    final data = await _getData();
    return data.menuConfig.sections.map((section) {
      return MenuSection(
        label: section.label,
        items: section.items.map<MenuItem>((item) {
          return MenuItem(
            id: item.id,
            title: item.title,
            icon: _getIconForId(item.id),
            type: _getTypeFromString(item.type),
            children: [],
            description: item.description,
          );
        }).toList(),
      );
    }).toList();
  }

  static Future<List<String>> getBirimler() async {
    await LocalStorageService.init();
    final data = await _getData();
    final jsonBirimler = data.appConstants.birimVerileri.keys.toList();
    final userBirimler = await LocalStorageService.getBirimler();
    final combined = {...jsonBirimler, ...userBirimler}.toList();
    return combined;
  }

  static Future<List<String>> getAltBirimler() async {
    await LocalStorageService.init();
    final data = await _getData();
    final jsonAltBirimler = data.appConstants.birimVerileri.values.expand((list) => list).toList();
    final userAltBirimler = await LocalStorageService.getAltBirimler();
    final combined = {...jsonAltBirimler, ...userAltBirimler}.toList();
    return combined;
  }

  static Future<List<String>> getDonemler() async {
    await LocalStorageService.init();
    final data = await _getData();
    final jsonDonemler = data.appConstants.donemler;
    final userDonemler = await LocalStorageService.getDonemler();
    final combined = {...jsonDonemler, ...userDonemler}.toList();
    return combined;
  }

  static Future<List<String>> getBranslar() async {
    await LocalStorageService.init();
    final data = await _getData();
    final jsonBranslar = data.appConstants.bransVerileri.keys.toList();
    final userBranslar = await LocalStorageService.getBranslar();
    final combined = {...jsonBranslar, ...userBranslar}.toList();
    return combined;
  }

  static Future<List<String>> getAlanlar() async {
    await LocalStorageService.init();
    final data = await _getData();
    final jsonAlanlar = data.appConstants.bransVerileri.values
        .expand((map) => map.keys)
        .toSet()
        .toList();
    final userAlanlar = await LocalStorageService.getAlanlar();
    final combined = {...jsonAlanlar, ...userAlanlar}.toList();
    return combined;
  }

  static Future<List<String>> getDersler() async {
    await LocalStorageService.init();
    final data = await _getData();
    final jsonDersler = data.appConstants.bransVerileri.values
        .expand((map) => map.values)
        .expand((list) => list)
        .toSet()
        .toList();
    final userDersler = await LocalStorageService.getDersler();
    final combined = {...jsonDersler, ...userDersler}.toList();
    return combined;
  }

  static Future<List<String>> childrenFor(String parentId) async {
    switch (parentId) {
      case 'birimler':
        return getBirimler();
      case 'alt_birimler':
        return getAltBirimler();
      case 'donemler':
        return getDonemler();
      case 'brans':
        return getBranslar();
      case 'alan':
        return getAlanlar();
      case 'dersler':
        return getDersler();
      case 'derslikler':
        return getDerslikler();
      default:
        return [];
    }
  }

  static Future<List<String>> getDerslikler() async {
    await LocalStorageService.init();
    final userDerslikler = await LocalStorageService.getDerslikler();
    final defaultDerslikler = ['Atölye A', 'Atölye B', 'Salon 1', 'Spor Salonu'];
    final combined = {...userDerslikler, ...defaultDerslikler}.toList();
    return combined;
  }

  static Future<MenuItem?> findByTitle(String title) async {
    final sections = await getSections();
    for (final section in sections) {
      for (final item in section.items) {
        if (item.title == title) return item;
        final children = await childrenFor(item.id);
        for (final child in children) {
          if (child == title) {
            return MenuItem(
              id: '${item.id}_$child',
              title: child,
              icon: item.icon,
              description: await _childDescription(item.id, child),
            );
          }
        }
      }
    }
    return null;
  }

  static Future<List<String>> altBirimlerForBirim(String birim) async {
    final data = await _getData();
    return data.appConstants.birimVerileri[birim] ?? [];
  }

  static Future<List<String>> alanlarForBrans(String brans) async {
    final data = await _getData();
    return data.appConstants.bransVerileri[brans]?.keys.toList() ?? [];
  }

  static Future<List<String>> derslerForAlan(String brans, String alan) async {
    final data = await _getData();
    return data.appConstants.bransVerileri[brans]?[alan] ?? [];
  }

  static Future<String?> parentBirimForAltBirim(String altBirim) async {
    final data = await _getData();
    for (final entry in data.appConstants.birimVerileri.entries) {
      if (entry.value.contains(altBirim)) return entry.key;
    }
    return null;
  }

  static Future<List<String>> parentBranslarForAlan(String alan) async {
    final data = await _getData();
    final result = <String>[];
    for (final entry in data.appConstants.bransVerileri.entries) {
      if (entry.value.containsKey(alan)) result.add(entry.key);
    }
    return result;
  }

  static Future<List<String>> parentAlanlarForDers(String ders) async {
    final data = await _getData();
    final result = <String>[];
    for (final bransEntry in data.appConstants.bransVerileri.entries) {
      for (final alanEntry in bransEntry.value.entries) {
        if (alanEntry.value.contains(ders)) result.add(alanEntry.key);
      }
    }
    return result.toSet().toList();
  }

  static Future<int> dersSayisiForAlan(String alan) async {
    final data = await _getData();
    var count = 0;
    for (final bransEntry in data.appConstants.bransVerileri.entries) {
      count += bransEntry.value[alan]?.length ?? 0;
    }
    return count;
  }

  static Future<String> _childDescription(String parentId, String child) async {
    final data = await _getData();
    switch (parentId) {
      case 'birimler':
        final altBirimler = data.appConstants.birimVerileri[child] ?? [];
        return 'Bu birime bağlı ${altBirimler.length} alt birim tanımlı.';
      case 'alt_birimler':
        return 'Alt birim merkezi / tesis kaydı.';
      case 'donemler':
        return 'Sezon dönemi tanımı ve bağlı kurslar.';
      case 'brans':
        final alanSayisi = data.appConstants.bransVerileri[child]?.length ?? 0;
        return '$child branşında $alanSayisi alan tanımlı.';
      case 'alan':
        final branslar = await parentBranslarForAlan(child);
        final dersSayisi = await dersSayisiForAlan(child);
        final bransMetni =
            branslar.isEmpty ? 'Tanımsız' : branslar.join(', ');
        return 'Branş: $bransMetni. $dersSayisi ders tanımlı.';
      case 'dersler':
        final alanlar = await parentAlanlarForDers(child);
        final alanMetni = alanlar.isEmpty ? 'Tanımsız' : alanlar.join(', ');
        return 'Alan: $alanMetni. Ders/atölye tanımı.';
      default:
        return '';
    }
  }

  static IconData _getIconForId(String id) {
    switch (id) {
      case 'mudurler':
        return Icons.supervisor_account;
      case 'birimler':
        return Icons.business;
      case 'alt_birimler':
        return Icons.location_city;
      case 'donemler':
        return Icons.date_range;
      case 'brans':
        return Icons.category;
      case 'alan':
        return Icons.layers;
      case 'dersler':
        return Icons.book;
      case 'kur_filtreleme':
        return Icons.filter_alt;
      case 'kurs_tanimlama':
        return Icons.add_box;
      default:
        return Icons.folder;
    }
  }

  static MenuItemType _getTypeFromString(String? type) {
    switch (type) {
      case 'expandable':
        return MenuItemType.expandable;
      case 'operation':
        return MenuItemType.operation;
      default:
        return MenuItemType.flat;
    }
  }
}
