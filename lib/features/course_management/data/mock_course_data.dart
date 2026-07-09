import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';
import 'package:kurs_yonetim_sistemi/core/services/local_storage_service.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/models/course_model.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/models/rule_settings_model.dart';

class MockCourseData {
  static Future<List<CourseModel>> initialCourses() async {
    await LocalStorageService.init();

    final data = await DataService.loadAppData();
    final jsonCourses = data.mockCourseData.initialCourses.map((courseData) {
      return CourseModel(
        id: courseData['id'] as int,
        birim: courseData['birim'] as String,
        altBirim: courseData['altBirim'] as String,
        donem: courseData['donem'] as String,
        brans: courseData['brans'] as String,
        alan: courseData['alan'] as String,
        ders: courseData['ders'] as String,
        derslik: courseData['derslik'] as String,
        cinsiyet: courseData['cinsiyet'] as String,
        egitmen: courseData['egitmen'] as String,
        sartlar: null, // JSON data has string sartlar, convert to null for now
        kural: null, // JSON data doesn't have kural field
      );
    }).toList();

    // Debug: JSON kursları
    // print('JSON kursları: ${jsonCourses.length}');

    final userCoursesData = await LocalStorageService.getCourses();
    // Debug: LocalStorage kursları
    // print('LocalStorage kursları: ${userCoursesData.length}');
    // for (var courseData in userCoursesData) {
    //   print('LocalStorage kurs: ${courseData['ders']}');
    // }

    final userCourses = userCoursesData.map((courseData) {
      RuleSettingsModel? sartlar;
      if (courseData['sartlar'] != null && courseData['sartlar'] is Map) {
        final sartData = courseData['sartlar'] as Map<String, dynamic>;
        sartlar = RuleSettingsModel(
          minYas: sartData['minYas'] as int,
          maxYas: sartData['maxYas'] as int,
          kontenjan: sartData['kontenjan'] as int,
          cinsiyet: sartData['cinsiyet'] as String,
          seviye: sartData['seviye'] as String,
          aciklama: sartData['aciklama'] as String? ?? '',
          aktif: sartData['aktif'] as bool,
        );
      }
      
      return CourseModel(
        id: courseData['id'] as int,
        birim: courseData['birim'] as String,
        altBirim: courseData['altBirim'] as String,
        donem: courseData['donem'] as String,
        brans: courseData['brans'] as String,
        alan: courseData['alan'] as String,
        ders: courseData['ders'] as String,
        derslik: courseData['derslik'] as String,
        cinsiyet: courseData['cinsiyet'] as String,
        egitmen: courseData['egitmen'] as String,
        sartlar: sartlar,
        kural: courseData['kural'] as String?,
      );
    }).toList();

    return [...jsonCourses, ...userCourses];
  }

  static Future<void> addCourse(CourseModel course) async {
    await LocalStorageService.init();
    final courseMap = {
      'id': course.id,
      'birim': course.birim,
      'altBirim': course.altBirim,
      'donem': course.donem,
      'brans': course.brans,
      'alan': course.alan,
      'ders': course.ders,
      'derslik': course.derslik,
      'cinsiyet': course.cinsiyet,
      'egitmen': course.egitmen,
      'sartlar': course.sartlar?.toJson(),
      'kural': course.kural,
    };
    // Debug: Kurs kaydediliyor
    // print('Kurs kaydediliyor: ${course.ders}');
    LocalStorageService.saveCourse(courseMap);
    // Debug: Kurs kaydedildi
    // print('Kurs kaydedildi: ${course.ders}');
  }

  static Future<void> removeCourse(int courseId) async {
    await LocalStorageService.init();
    LocalStorageService.removeCourse(courseId);
  }
}
