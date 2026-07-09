import 'package:flutter/services.dart' show rootBundle;
import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';

class DataService {
  static const String _dataPath = 'assets/data.json';

  static Future<AppDataModel> loadAppData() async {
    try {
      final jsonString = await rootBundle.loadString(_dataPath);
      return await AppDataModel.loadFromJson(jsonString);
    } catch (e) {
      throw Exception('Veri yüklenirken hata oluştu: $e');
    }
  }
}
