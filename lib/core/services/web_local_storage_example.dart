import 'dart:convert';
import 'dart:html' as html;

class WebLocalStorageExample {
  static const String _coursesKey = 'user_courses';

  static void saveCourse(Map<String, dynamic> course) {
    try {
      final courses = getCourses();
      courses.add(course);
      final coursesJson = jsonEncode(courses);
      html.window.localStorage[_coursesKey] = coursesJson;
      print('✓ Course saved: ${course['ders']}');
      print('✓ Total courses in localStorage: ${courses.length}');
    } catch (e) {
      print('✗ Error saving course: $e');
    }
  }

  static List<Map<String, dynamic>> getCourses() {
    try {
      final coursesJson = html.window.localStorage[_coursesKey];
      if (coursesJson == null || coursesJson.isEmpty) {
        print('No courses found in localStorage');
        return [];
      }
      final List<dynamic> decoded = jsonDecode(coursesJson);
      print('✓ Loaded ${decoded.length} courses from localStorage');
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      print('✗ Error loading courses: $e');
      return [];
    }
  }

  static void removeCourse(int courseId) {
    try {
      final courses = getCourses();
      courses.removeWhere((course) => course['id'] == courseId);
      final coursesJson = jsonEncode(courses);
      html.window.localStorage[_coursesKey] = coursesJson;
      print('✓ Course removed: $courseId');
    } catch (e) {
      print('✗ Error removing course: $e');
    }
  }

  static void clearAllCourses() {
    try {
      html.window.localStorage.remove(_coursesKey);
      print('✓ All courses cleared');
    } catch (e) {
      print('✗ Error clearing courses: $e');
    }
  }

  static bool isLocalStorageAvailable() {
    try {
      final test = 'test';
      html.window.localStorage[test] = test;
      html.window.localStorage.remove(test);
      return true;
    } catch (e) {
      print('✗ localStorage not available: $e');
      return false;
    }
  }

  static void debugLocalStorage() {
    print('=== LocalStorage Debug ===');
    print('Available keys: ${html.window.localStorage.keys}');
    print('Total items: ${html.window.localStorage.length}');
    for (var key in html.window.localStorage.keys) {
      final value = html.window.localStorage[key];
      print('  $key: ${value?.substring(0, value.length > 50 ? 50 : value.length)}...');
    }
    print('========================');
  }
}

