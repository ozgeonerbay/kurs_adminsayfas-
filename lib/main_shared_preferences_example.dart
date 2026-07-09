import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Course {
  final int id;
  final String ders;
  final String egitmen;

  Course({
    required this.id,
    required this.ders,
    required this.egitmen,
  });

  // Convert to Map for JSON encoding
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ders': ders,
      'egitmen': egitmen,
    };
  }

  // Create from Map for JSON decoding
  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as int,
      ders: json['ders'] as String,
      egitmen: json['egitmen'] as String,
    );
  }

  @override
  String toString() => 'Course(id: $id, ders: $ders)';
}


class CourseStorageService {
  static const String _storageKey = 'user_courses';
  static SharedPreferences? _prefs;
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) {
      print('SharedPreferences already initialized');
      return;
    }

    print('=== Initializing SharedPreferences ===');
    try {
      _prefs = await SharedPreferences.getInstance();
      _isInitialized = true;
      print('✓ SharedPreferences initialized successfully');
      
      _debugStorage();
    } catch (e) {
      print('✗ SharedPreferences initialization failed: $e');
      _isInitialized = false;
    }
  }

  static Future<void> saveCourses(List<Course> courses) async {
    if (!_isInitialized || _prefs == null) {
      print('✗ Cannot save: SharedPreferences not initialized');
      throw Exception('SharedPreferences not initialized');
    }

    try {
      print('=== Saving courses to SharedPreferences ===');
      print('Courses to save: ${courses.length}');

      final coursesJson = courses.map((course) => course.toJson()).toList();
      final jsonString = jsonEncode(coursesJson);
      
      print('JSON string length: ${jsonString.length}');
      print('JSON preview: ${jsonString.substring(0, jsonString.length > 100 ? 100 : jsonString.length)}...');

      
      final savedData = _prefs!.getString(_storageKey);
      if (savedData == jsonString) {
        print('✓ Successfully saved ${courses.length} courses to SharedPreferences');
        print('✓ Storage key: $_storageKey');
        print('✓ Data verified in storage');
      } else {
        print('✗ Save verification failed!');
        throw Exception('Save verification failed');
      }
    } catch (e) {
      print('✗ Error saving courses: $e');
      print('✗ Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  static Future<List<Course>> loadCourses() async {
    if (!_isInitialized || _prefs == null) {
      print('✗ Cannot load: SharedPreferences not initialized');
      return [];
    }

    try {
      print('=== Loading courses from SharedPreferences ===');
      
      final jsonString = _prefs!.getString(_storageKey);
      
      if (jsonString == null || jsonString.isEmpty) {
        print('No courses found in SharedPreferences (key: $_storageKey)');
        return [];
      }

      print('JSON string length: ${jsonString.length}');

      final List<dynamic> decoded = jsonDecode(jsonString);
      print('Decoded ${decoded.length} items from JSON');

      final courses = decoded
          .map((item) => Course.fromJson(item as Map<String, dynamic>))
          .toList();

      print('✓ Loaded ${courses.length} courses from SharedPreferences');
      return courses;
    } catch (e) {
      print('✗ Error loading courses: $e');
      print('✗ Stack trace: ${StackTrace.current}');
      return [];
    }
  }

  static Future<void> clearCourses() async {
    if (!_isInitialized || _prefs == null) {
      print('✗ Cannot clear: SharedPreferences not initialized');
      return;
    }

    try {
      await _prefs!.remove(_storageKey);
      print('✓ Cleared all courses from SharedPreferences');
    } catch (e) {
      print('✗ Error clearing courses: $e');
    }
  }

  static void _debugStorage() {
    if (_prefs == null) return;
    
    print('=== SharedPreferences Debug ===');
    print('Storage key: $_storageKey');
    final data = _prefs!.getString(_storageKey);
    if (data != null) {
      print('Data exists: YES');
      print('Data length: ${data.length}');
      print('Data preview: ${data.substring(0, data.length > 100 ? 100 : data.length)}...');
    } else {
      print('Data exists: NO');
    }
    print('========================');
  }
}

void main() async {
  await CourseStorageService.initialize();
  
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
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    print('=== initState called ===');
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    print('=== Loading courses ===');
    
    setState(() {
      _isLoading = true;
    });

    try {
      final courses = await CourseStorageService.loadCourses();
      
      if (mounted) {
        setState(() {
          _courses = courses;
          _isLoading = false;
        });
        print('✓ State updated with ${courses.length} courses');
      }
    } catch (e) {
      print('✗ Error loading courses: $e');
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addCourse() async {
    print('=== Adding course ===');

    final newCourse = Course(
      id: DateTime.now().millisecondsSinceEpoch,
      ders: 'Test Course ${DateTime.now().second}',
      egitmen: 'Test Instructor',
    );

    setState(() {
      _courses.add(newCourse);
    });

    setState(() {
      _isSaving = true;
    });

    try {
      await CourseStorageService.saveCourses(_courses);
      
      print('✓ Course saved successfully');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Course saved successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('✗ Error saving course: $e');
      
      setState(() {
        _courses.removeWhere((c) => c.id == newCourse.id);
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save course: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _removeCourse(int courseId) async {
    print('=== Removing course: $courseId ===');

    setState(() {
      _courses.removeWhere((course) => course.id == courseId);
    });

    try {
      await CourseStorageService.saveCourses(_courses);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Course removed successfully!'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('✗ Error removing course: $e');
    }
  }

  Future<void> _clearAllCourses() async {
    print('=== Clearing all courses ===');

    setState(() {
      _courses.clear();
    });

    try {
      await CourseStorageService.clearCourses();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All courses cleared!'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('✗ Error clearing courses: $e');
    }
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
            tooltip: 'Reload from storage',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearAllCourses,
            tooltip: 'Clear all courses',
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSaving ? null : _addCourse,
        icon: _isSaving 
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.add),
        label: Text(_isSaving ? 'Saving...' : 'Add Course'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading courses...'),
          ],
        ),
      );
    }

    if (_courses.isEmpty) {
      return Center(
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
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add a course to get started',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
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
            subtitle: Text(course.egitmen),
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
    );
  }
}

