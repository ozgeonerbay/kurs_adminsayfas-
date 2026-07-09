import 'dart:convert';
import 'dart:html' as html;
import 'package:flutter/material.dart';

class Course {
  final int id;
  final String ders;
  final String egitmen;

  Course({
    required this.id,
    required this.ders,
    required this.egitmen,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ders': ders,
      'egitmen': egitmen,
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] as int,
      ders: map['ders'] as String,
      egitmen: map['egitmen'] as String,
    );
  }
}

class LocalStorageService {
  static const String _coursesKey = 'user_courses';
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) {
      print('LocalStorage already initialized');
      return;
    }

    print('=== Initializing LocalStorage ===');
    
    await Future.delayed(const Duration(milliseconds: 50));
    
    try {
      final testKey = '__test__';
      html.window.localStorage[testKey] = 'test';
      html.window.localStorage.remove(testKey);
      _isInitialized = true;
      print('✓ LocalStorage initialized successfully');
    } catch (e) {
      print('✗ LocalStorage initialization failed: $e');
      _isInitialized = false;
    }
  }

  static bool get isInitialized => _isInitialized;

  static void saveCourses(List<Course> courses) {
    if (!_isInitialized) {
      print('✗ Cannot save: LocalStorage not initialized');
      return;
    }

    try {
      final coursesMap = courses.map((c) => c.toMap()).toList();
      final coursesJson = jsonEncode(coursesMap);
      html.window.localStorage[_coursesKey] = coursesJson;
      
      final savedData = html.window.localStorage[_coursesKey];
      if (savedData == coursesJson) {
        print('✓ Saved ${courses.length} courses to localStorage');
      } else {
        print('✗ Save verification failed');
      }
    } catch (e) {
      print('✗ Save error: $e');
    }
  }

  static List<Course> getCourses() {
    if (!_isInitialized) {
      print('✗ Cannot load: LocalStorage not initialized');
      return [];
    }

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
      print('✗ Load error: $e');
      return [];
    }
  }

  static void debugLocalStorage() {
    print('=== LocalStorage Debug ===');
    print('Initialized: $_isInitialized');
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
  
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    print('=== initState called ===');
    
    _initializeAndLoadData();
  }

  Future<void> _initializeAndLoadData() async {
    print('=== Starting initialization ===');
    
    await LocalStorageService.initialize();
    
    LocalStorageService.debugLocalStorage();
    
    await _loadCourses();
  }

  Future<void> _loadCourses() async {
    print('=== Loading courses ===');
    
    // Set loading state to prevent UI from showing empty list
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    await Future.delayed(const Duration(milliseconds: 100));

    try {
      final loadedCourses = LocalStorageService.getCourses();
      
      print('=== Loaded ${loadedCourses.length} courses ===');
      
      if (mounted) {
        setState(() {
          _courses = loadedCourses;
          _isLoading = false;
        });
        print('✓ State updated with loaded courses');
      }
    } catch (e) {
      print('✗ Error loading courses: $e');
      
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load courses: $e';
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

    LocalStorageService.saveCourses(_courses);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added: ${newCourse.ders}'),
          backgroundColor: Colors.green,
        ),
      );
    }

    print('✓ Course added and saved');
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
          content: Text('Course removed'),
          backgroundColor: Colors.orange,
        ),
      );
    }

    print('✓ Course removed and storage updated');
  }

  @override
  Widget build(BuildContext context) {
    print('=== Building widget, courses: ${_courses.length}, loading: $_isLoading ===');
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kurs Yönetim Sistemi'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              print('=== Manual reload triggered ===');
              _loadCourses();
            },
            tooltip: 'Reload from localStorage',
          ),
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () {
              LocalStorageService.debugLocalStorage();
            },
            tooltip: 'Debug localStorage',
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCourse,
        icon: const Icon(Icons.add),
        label: const Text('Add Course'),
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

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadCourses,
              child: const Text('Retry'),
            ),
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

