import 'dart:convert';
import 'package:kurs_yonetim_sistemi/features/dashboard/models/rule_settings_model.dart';

class CourseModel {
  final int id;
  final String birim;
  final String altBirim;
  final String donem;
  final String brans;
  final String alan;
  final String ders;
  final String derslik;
  final String cinsiyet;
  final String egitmen;
  final RuleSettingsModel? sartlar;
  final String? kural;

  CourseModel({
    required this.id,
    required this.birim,
    required this.altBirim,
    required this.donem,
    required this.brans,
    required this.alan,
    required this.ders,
    required this.derslik,
    required this.cinsiyet,
    required this.egitmen,
    this.sartlar,
    this.kural,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'birim': birim,
      'altBirim': altBirim,
      'donem': donem,
      'brans': brans,
      'alan': alan,
      'ders': ders,
      'derslik': derslik,
      'cinsiyet': cinsiyet,
      'egitmen': egitmen,
      'sartlar': sartlar?.toJson(),
      'kural': kural,
    };
  }

  String toJson() => json.encode(toMap());
}