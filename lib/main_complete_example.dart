import 'dart:convert';
import 'dart:html' as html;
import 'package:flutter/material.dart';

class Course {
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
  final String sartlar;

  Course({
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
    required this.sartlar,
  });

  // Convert to Map for JSON encoding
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
      'sartlar': sartlar,
    };
  }

  // Create from Map for JSON decoding
  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] as int,
      birim: map['birim'] as String,
      altBirim: map['altBirim'] as String,
      donem: map['donem'] as String,
      brans: map['brans'] as String,
      alan: map['alan'] as String,
      ders: map['ders'] as String,
      derslik: map['derslik'] as String,
      cinsiyet: map['cinsiyet'] as String,
      egitmen: map['egitmen'] as String,
      sartlar: map['sartlar'] as String,
    );
  }

  @override
  String toString() {
    return 'Course(id: $id, ders: $ders, egitmen: $egitmen)';
  }
}

class LocalStorageService {
  static const String _coursesKey = 'user_courses';

  static void saveCourses(List<Course> courses) {
    try {
      final coursesMap = courses.map((c) => c.toMap()).toList();
      final coursesJson = jsonEncode(coursesMap);
      html.window.localStorage[_coursesKey] = coursesJson;
      
      final savedData = html.window.localStorage[_coursesKey];
      if (savedData == coursesJson) {
        print('✓ Successfully saved ${courses.length} courses to localStorage');
        print('✓ Storage key: $_coursesKey');
      } else {
        print('✗ Save verification failed!');
      }
    } catch (e) {
      print('✗ Error saving courses: $e');
      print('✗ Stack trace: ${StackTrace.current}');
    }
  }

  static List<Course> getCourses() {
    try {
      final coursesJson = html.window.localStorage[_coursesKey];
      if (coursesJson == null || coursesJson.isEmpty) {
        print('No courses in localStorage (key: $_coursesKey)');
        return [];
      }
      
      final List<dynamic> decoded = jsonDecode(coursesJson);
      final courses = decoded
          .map((item) => Course.fromMap(item as Map<String, dynamic>))
          .toList();
      
      print('✓ Loaded ${courses.length} courses from localStorage');
      return courses;
    } catch (e) {
      print('✗ Error loading courses: $e');
      print('✗ Stack trace: ${StackTrace.current}');
      return [];
    }
  }

  static void debugLocalStorage() {
    print('=== LocalStorage Debug ===');
    print('Available keys: ${html.window.localStorage.keys}');
    print('Total items: ${html.window.localStorage.length}');
    for (var key in html.window.localStorage.keys) {
      final value = html.window.localStorage[key];
      final preview = value != null && value.length > 50
          ? '${value.substring(0, 50)}...'
          : value;
      print('  $key: $preview');
    }
    print('========================');
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kurs Yönetim Sistemi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const CourseManagementPage(),
    );
  }
}

class CourseManagementPage extends StatefulWidget {
  const CourseManagementPage({super.key});

  @override
  State<CourseManagementPage> createState() => _CourseManagementPageState();
}

class _CourseManagementPageState extends State<CourseManagementPage> {
  List<Course> _courses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    print('=== Loading courses from localStorage ===');
    LocalStorageService.debugLocalStorage();
    
    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 100));
    
    final courses = LocalStorageService.getCourses();
    
    setState(() {
      _courses = courses;
      _isLoading = false;
    });
    
    print('=== Courses loaded: ${_courses.length} ===');
  }

  // Add course and immediately save to localStorage
  Future<void> _addCourse() async {
    final newCourse = Course(
      id: DateTime.now().millisecondsSinceEpoch,
      birim: 'Kültür İşleri',
      altBirim: 'Dr.Kadir Topbaş Kültür Sanat Merkezi',
      donem: 'Cemil Meriç Kültür Sanat Sezonu',
      brans: 'Sanat Kursları',
      alan: 'El Sanatları',
      ders: 'Ebru',
      derslik: 'Atölye',
      cinsiyet: 'Karma',
      egitmen: 'Özge ÖNERBAY',
      sartlar: 'Yok',
    );

    print('=== Adding new course ===');
    print('Course: $newCourse');

    setState(() {
      _courses.add(newCourse);
    });

    LocalStorageService.saveCourses(_courses);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Course saved successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }

    print('=== Course added and saved ===');
  }

  Future<void> _removeCourse(int courseId) async {
    print('=== Removing course: $courseId ===');

    setState(() {
      _courses.removeWhere((course) => course.id == courseId);
    });

    LocalStorageService.saveCourses(_courses);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Course removed successfully!'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
    }

    print('=== Course removed and localStorage updated ===');
  }

  Future<void> _clearAllCourses() async {
    print('=== Clearing all courses ===');

    setState(() {
      _courses.clear();
    });

    LocalStorageService.saveCourses(_courses);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All courses cleared!'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }

    print('=== All courses cleared ===');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kurs Yönetim Sistemi'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCourses,
            tooltip: 'Reload from localStorage',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearAllCourses,
            tooltip: 'Clear all courses',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _courses.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.folder_open,
                        size: 64,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No courses found',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Add a course to get started',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _courses.length,
                  itemBuilder: (context, index) {
                    final course = _courses[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          course.ders,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${course.egitmen} • ${course.birim}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeCourse(course.id),
                        ),
                        leading: CircleAvatar(
                          child: Text('${index + 1}'),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCourse,
        icon: const Icon(Icons.add),
        label: const Text('Add Course'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
    );
  }
}

