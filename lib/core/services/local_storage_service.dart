import 'dart:convert';
import 'dart:html' as html;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _coursesKey = 'user_added_courses';
  static const String _birimlerKey = 'user_added_birimler';
  static const String _altBirimlerKey = 'user_added_alt_birimler';
  static const String _donemlerKey = 'user_added_donemler';
  static const String _branslarKey = 'user_added_branslar';
  static const String _alanlarKey = 'user_added_alanlar';
  static const String _derslerKey = 'user_added_dersler';
  static const String _dersliklerKey = 'user_added_derslikler';
  static const String _sartlarKey = 'user_added_sartlar';
  static const String _kurallarKey = 'user_added_kurallar';

  static SharedPreferences? _prefs;
  static bool _isWeb = false;

  static Future<void> init() async {
    _isWeb = kIsWeb;
    if (_isWeb) {
      print('LocalStorageService initialized for Web');
    } else {
      _prefs = await SharedPreferences.getInstance();
      print('LocalStorageService initialized for Mobile/Desktop');
    }
  }

  static Future<void> saveCourse(Map<String, dynamic> course) async {
    if (_isWeb) {
      try {
        final courses = getCoursesSync();
        courses.add(course);
        final coursesJson = jsonEncode(courses);
        html.window.localStorage[_coursesKey] = coursesJson;
        print('Course saved to web localStorage: ${course['ders']}');
      } catch (e) {
        print('Web localStorage save error: $e');
      }
    } else {
      if (_prefs == null) {
        print('SharedPreferences not initialized');
        return;
      }
      final courses = await getCourses();
      courses.add(course);
      await _prefs!.setString(_coursesKey, jsonEncode(courses));
    }
  }

  static Future<void> removeCourse(int courseId) async {
    if (_isWeb) {
      try {
        final courses = getCoursesSync();
        courses.removeWhere((course) => course['id'] == courseId);
        final coursesJson = jsonEncode(courses);
        html.window.localStorage[_coursesKey] = coursesJson;
      } catch (e) {
        print('Web localStorage remove error: $e');
      }
    } else {
      if (_prefs == null) {
        print('SharedPreferences not initialized');
        return;
      }
      final courses = await getCourses();
      courses.removeWhere((course) => course['id'] == courseId);
      await _prefs!.setString(_coursesKey, jsonEncode(courses));
    }
  }

  static Future<List<Map<String, dynamic>>> getCourses() async {
    if (_isWeb) {
      return getCoursesSync();
    } else {
      if (_prefs == null) {
        print('SharedPreferences not initialized');
        return [];
      }
      final coursesJson = _prefs!.getString(_coursesKey);
      if (coursesJson == null) return [];
      final List<dynamic> decoded = jsonDecode(coursesJson);
      return decoded.cast<Map<String, dynamic>>();
    }
  }

  static List<Map<String, dynamic>> getCoursesSync() {
    try {
      final coursesJson = html.window.localStorage[_coursesKey];
      if (coursesJson == null) {
        print('No courses in web localStorage');
        return [];
      }
      final List<dynamic> decoded = jsonDecode(coursesJson);
      print('Loaded ${decoded.length} courses from web localStorage');
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      print('Web localStorage get error: $e');
      return [];
    }
  }

  static Future<void> addBirim(String birim) async {
    final birimler = await getBirimler();
    if (!birimler.contains(birim)) {
      birimler.add(birim);
      if (_isWeb) {
        html.window.localStorage[_birimlerKey] = jsonEncode(birimler);
      }
    }
  }

  static Future<List<String>> getBirimler() async {
    if (_isWeb) {
      final birimlerJson = html.window.localStorage[_birimlerKey];
      if (birimlerJson == null) return [];
      final List<dynamic> decoded = jsonDecode(birimlerJson);
      return decoded.cast<String>();
    }
    return [];
  }

  static Future<void> addAltBirim(String altBirim) async {
    final altBirimler = await getAltBirimler();
    if (!altBirimler.contains(altBirim)) {
      altBirimler.add(altBirim);
      if (_isWeb) {
        html.window.localStorage[_altBirimlerKey] = jsonEncode(altBirimler);
      }
    }
  }

  static Future<List<String>> getAltBirimler() async {
    if (_isWeb) {
      final altBirimlerJson = html.window.localStorage[_altBirimlerKey];
      if (altBirimlerJson == null) return [];
      final List<dynamic> decoded = jsonDecode(altBirimlerJson);
      return decoded.cast<String>();
    }
    return [];
  }

  static Future<void> addDonem(String donem) async {
    final donemler = await getDonemler();
    if (!donemler.contains(donem)) {
      donemler.add(donem);
      if (_isWeb) {
        html.window.localStorage[_donemlerKey] = jsonEncode(donemler);
      }
    }
  }

  static Future<List<String>> getDonemler() async {
    if (_isWeb) {
      final donemlerJson = html.window.localStorage[_donemlerKey];
      if (donemlerJson == null) return [];
      final List<dynamic> decoded = jsonDecode(donemlerJson);
      return decoded.cast<String>();
    }
    return [];
  }

  static Future<void> addBrans(String brans) async {
    final branslar = await getBranslar();
    if (!branslar.contains(brans)) {
      branslar.add(brans);
      if (_isWeb) {
        html.window.localStorage[_branslarKey] = jsonEncode(branslar);
      }
    }
  }

  static Future<List<String>> getBranslar() async {
    if (_isWeb) {
      final branslarJson = html.window.localStorage[_branslarKey];
      if (branslarJson == null) return [];
      final List<dynamic> decoded = jsonDecode(branslarJson);
      return decoded.cast<String>();
    }
    return [];
  }

  static Future<void> addAlan(String alan) async {
    final alanlar = await getAlanlar();
    if (!alanlar.contains(alan)) {
      alanlar.add(alan);
      if (_isWeb) {
        html.window.localStorage[_alanlarKey] = jsonEncode(alanlar);
      }
    }
  }

  static Future<List<String>> getAlanlar() async {
    if (_isWeb) {
      final alanlarJson = html.window.localStorage[_alanlarKey];
      if (alanlarJson == null) return [];
      final List<dynamic> decoded = jsonDecode(alanlarJson);
      return decoded.cast<String>();
    }
    return [];
  }

  static Future<void> addDers(String ders) async {
    final dersler = await getDersler();
    if (!dersler.contains(ders)) {
      dersler.add(ders);
      if (_isWeb) {
        html.window.localStorage[_derslerKey] = jsonEncode(dersler);
      }
    }
  }

  static Future<List<String>> getDersler() async {
    if (_isWeb) {
      final derslerJson = html.window.localStorage[_derslerKey];
      if (derslerJson == null) return [];
      final List<dynamic> decoded = jsonDecode(derslerJson);
      return decoded.cast<String>();
    }
    return [];
  }

  static Future<void> removeBirim(String birim) async {
    final birimler = await getBirimler();
    birimler.remove(birim);
    if (_isWeb) {
      html.window.localStorage[_birimlerKey] = jsonEncode(birimler);
    }
  }

  static Future<void> removeAltBirim(String altBirim) async {
    final altBirimler = await getAltBirimler();
    altBirimler.remove(altBirim);
    if (_isWeb) {
      html.window.localStorage[_altBirimlerKey] = jsonEncode(altBirimler);
    }
  }

  static Future<void> removeDonem(String donem) async {
    final donemler = await getDonemler();
    donemler.remove(donem);
    if (_isWeb) {
      html.window.localStorage[_donemlerKey] = jsonEncode(donemler);
    }
  }

  static Future<void> removeBrans(String brans) async {
    final branslar = await getBranslar();
    branslar.remove(brans);
    if (_isWeb) {
      html.window.localStorage[_branslarKey] = jsonEncode(branslar);
    }
  }

  static Future<void> removeAlan(String alan) async {
    final alanlar = await getAlanlar();
    alanlar.remove(alan);
    if (_isWeb) {
      html.window.localStorage[_alanlarKey] = jsonEncode(alanlar);
    }
  }

  static Future<void> removeDers(String ders) async {
    final dersler = await getDersler();
    dersler.remove(ders);
    if (_isWeb) {
      html.window.localStorage[_derslerKey] = jsonEncode(dersler);
    }
  }

  static Future<void> addDerslik(String derslik) async {
    final derslikler = await getDerslikler();
    if (!derslikler.contains(derslik)) {
      derslikler.add(derslik);
      if (_isWeb) {
        html.window.localStorage[_dersliklerKey] = jsonEncode(derslikler);
      }
    }
  }

  static Future<List<String>> getDerslikler() async {
    if (_isWeb) {
      final dersliklerJson = html.window.localStorage[_dersliklerKey];
      if (dersliklerJson == null) return [];
      final List<dynamic> decoded = jsonDecode(dersliklerJson);
      return decoded.cast<String>();
    }
    return [];
  }

  static Future<void> removeDerslik(String derslik) async {
    final derslikler = await getDerslikler();
    derslikler.remove(derslik);
    if (_isWeb) {
      html.window.localStorage[_dersliklerKey] = jsonEncode(derslikler);
    }
  }

  static Future<void> clearAll() async {
    if (_isWeb) {
      html.window.localStorage.clear();
    }
  }

  // Şartlar (RuleSettingsModel) için localStorage metodları
  static Future<void> saveSartlar(List<Map<String, dynamic>> sartlar) async {
    if (_isWeb) {
      try {
        final sartlarJson = jsonEncode(sartlar);
        html.window.localStorage[_sartlarKey] = sartlarJson;
      } catch (e) {
        print('Web localStorage save sartlar error: $e');
      }
    } else {
      if (_prefs == null) {
        print('SharedPreferences not initialized');
        return;
      }
      await _prefs!.setString(_sartlarKey, jsonEncode(sartlar));
    }
  }

  static Future<List<Map<String, dynamic>>> getSartlar() async {
    if (_isWeb) {
      try {
        final sartlarJson = html.window.localStorage[_sartlarKey];
        if (sartlarJson == null) return [];
        final List<dynamic> decoded = jsonDecode(sartlarJson);
        return decoded.cast<Map<String, dynamic>>();
      } catch (e) {
        print('Web localStorage get sartlar error: $e');
        return [];
      }
    } else {
      if (_prefs == null) {
        print('SharedPreferences not initialized');
        return [];
      }
      final sartlarJson = _prefs!.getString(_sartlarKey);
      if (sartlarJson == null) return [];
      final List<dynamic> decoded = jsonDecode(sartlarJson);
      return decoded.cast<Map<String, dynamic>>();
    }
  }

  // Kurallar (sadece açıklama string) için localStorage metodları
  static Future<void> saveKurallar(List<String> kurallar) async {
    if (_isWeb) {
      try {
        final kurallarJson = jsonEncode(kurallar);
        html.window.localStorage[_kurallarKey] = kurallarJson;
      } catch (e) {
        print('Web localStorage save kurallar error: $e');
      }
    } else {
      if (_prefs == null) {
        print('SharedPreferences not initialized');
        return;
      }
      await _prefs!.setString(_kurallarKey, jsonEncode(kurallar));
    }
  }

  static Future<List<String>> getKurallar() async {
    if (_isWeb) {
      try {
        final kurallarJson = html.window.localStorage[_kurallarKey];
        if (kurallarJson == null) return [];
        final List<dynamic> decoded = jsonDecode(kurallarJson);
        return decoded.cast<String>();
      } catch (e) {
        print('Web localStorage get kurallar error: $e');
        return [];
      }
    } else {
      if (_prefs == null) {
        print('SharedPreferences not initialized');
        return [];
      }
      final kurallarJson = _prefs!.getString(_kurallarKey);
      if (kurallarJson == null) return [];
      final List<dynamic> decoded = jsonDecode(kurallarJson);
      return decoded.cast<String>();
    }
  }
}
