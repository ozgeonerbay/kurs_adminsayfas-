import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/data/mock_course_data.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/models/course_model.dart';

class CourseListNotifier extends StateNotifier<List<CourseModel>> {
  CourseListNotifier() : super([]) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final courses = await MockCourseData.initialCourses();
      state = courses;
    } catch (e) {
      state = [];
    }
  }

  void addCourse(CourseModel course) {
    state = [...state, course];
  }
}

final courseListProvider =
    StateNotifierProvider<CourseListNotifier, List<CourseModel>>(
  (ref) => CourseListNotifier(),
);

final selectedCourseProvider = StateProvider<CourseModel?>((ref) => null);
