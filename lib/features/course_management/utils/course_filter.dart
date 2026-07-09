import 'package:kurs_yonetim_sistemi/features/course_management/models/course_model.dart';

class CourseFilter {
  static List<CourseModel> filterByTitle(
    List<CourseModel> courses,
    String activeTitle,
  ) {
    if (activeTitle == 'Kur Filtrelemesi') return courses;

    return courses.where((course) {
      return course.birim == activeTitle ||
          course.altBirim == activeTitle ||
          course.donem == activeTitle ||
          course.brans == activeTitle ||
          course.alan == activeTitle ||
          course.ders == activeTitle;
    }).toList();
  }
}
