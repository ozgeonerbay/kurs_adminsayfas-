import 'dart:convert';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

class JsonAssetService {
  static Future<List<Course>> loadDefaultCourses() async {
    try {
      print('=== Loading default courses from JSON asset ===');
      
      final jsonString = await rootBundle.loadString('assets/data.json');
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
      
      // Adjust this path based on your actual JSON structure
      final mockCourseData = jsonData['mockCourseData'] as Map<String, dynamic>?;
      final coursesList = mockCourseData?['initialCourses'] as List<dynamic>?;
      
      if (coursesList == null) {
        print('No courses found in JSON asset');
        return [];
      }
      
      final courses = coursesList
          .map((item) => Course.fromMap(item as Map<String, dynamic>))
          .toList();
      
      print('✓ Loaded ${courses.length} default courses from JSON asset');
      return courses;
    } catch (e) {
      print('✗ Error loading JSON asset: $e');
      return [];
    }
  }

  /// Simulated default courses for testing (when JSON file not available)
  static List<Course> getSimulatedDefaultCourses() {
    return [
      Course(
        id: 1,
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
      ),
    ];
  }
}

class LocalStorageService {
  static const String _userCoursesKey = 'user_courses';

  /// Save ONLY user-added courses to localStorage
  /// Never save default JSON courses here
  static void saveUserCourses(List<Course> userCourses) {
    try {
      final coursesMap = userCourses.map((c) => c.toMap()).toList();
      final coursesJson = jsonEncode(coursesMap);
      html.window.localStorage[_userCoursesKey] = coursesJson;
      
      print('✓ Saved ${userCourses.length} user courses to localStorage');
      print('✓ Storage key: $_userCoursesKey');
    } catch (e) {
      print('✗ Error saving user courses: $e');
    }
  }

  /// Load user-added courses from localStorage
  static List<Course> getUserCourses() {
    try {
      final coursesJson = html.window.localStorage[_userCoursesKey];
      if (coursesJson == null || coursesJson.isEmpty) {
        print('No user courses in localStorage (key: $_userCoursesKey)');
        return [];
      }
      
      final List<dynamic> decoded = jsonDecode(coursesJson);
      final courses = decoded
          .map((item) => Course.fromMap(item as Map<String, dynamic>))
          .toList();
      
      print('✓ Loaded ${courses.length} user courses from localStorage');
      return courses;
    } catch (e) {
      print('✗ Error loading user courses: $e');
      return [];
    }
  }

  /// Debug helper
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

class DataMergeService {
  static Future<List<Course>> mergeCourses() async {
    print('=== Starting data merge ===');
    
    // Step 1: Load default courses from JSON asset
    print('Step 1: Loading default courses from JSON asset');
    final defaultCourses = await JsonAssetService.loadDefaultCourses();
    
    // Fallback to simulated courses if JSON loading fails
    if (defaultCourses.isEmpty) {
      print('Using simulated default courses');
      final simulated = JsonAssetService.getSimulatedDefaultCourses();
      defaultCourses.addAll(simulated);
    }
    
    print('Default courses count: ${defaultCourses.length}');
    
    // Step 2: Load user courses from localStorage
    print('Step 2: Loading user courses from localStorage');
    final userCourses = LocalStorageService.getUserCourses();
    print('User courses count: ${userCourses.length}');
    
    // Step 3: Merge both lists
    // IMPORTANT: We keep both default and user courses
    // We do NOT overwrite user courses with default courses
    final mergedCourses = [...defaultCourses, ...userCourses];
    
    print('✓ Merged total courses: ${mergedCourses.length}');
    print('  - Default courses: ${defaultCourses.length}');
    print('  - User courses: ${userCourses.length}');
    
    return mergedCourses;
  }

  static void addUserCourse(Course newCourse, List<Course> currentUserCourses) {
    print('=== Adding new user course ===');
    print('Course: $newCourse');
    
    // Add to user courses list
    final updatedUserCourses = [...currentUserCourses, newCourse];
    
    // Save ONLY user courses to localStorage
    // Default courses are NOT saved here (they come from JSON)
    LocalStorageService.saveUserCourses(updatedUserCourses);
    
    print('✓ User course added and saved to localStorage');
  }

  /// Remove a user course from localStorage
  static void removeUserCourse(int courseId, List<Course> currentUserCourses) {
    print('=== Removing user course: $courseId ===');
    
    // Remove from user courses list
    final updatedUserCourses = currentUserCourses
        .where((course) => course.id != courseId)
        .toList();
    
    // Save updated user courses to localStorage
    LocalStorageService.saveUserCourses(updatedUserCourses);
    
    print('✓ User course removed from localStorage');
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
  // Complete merged list (default + user courses)
  List<Course> _allCourses = [];
  
  // Only user-added courses (for localStorage operations)
  List<Course> _userCourses = [];
  
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    print('=== initState called ===');
    _loadAndMergeData();
  }

  Future<void> _loadAndMergeData() async {
    print('=== Loading and merging data ===');
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // CRITICAL: Merge default JSON courses with user localStorage courses
      final mergedCourses = await DataMergeService.mergeCourses();
      
      // Separate user courses from default courses
      // We need to track user courses separately for localStorage operations
      final userCourses = LocalStorageService.getUserCourses();
      
      if (mounted) {
        setState(() {
          _allCourses = mergedCourses; // Complete merged list for UI
          _userCourses = userCourses; // Only user courses for localStorage
          _isLoading = false;
        });
        
        print('✓ State updated with merged data');
        print('  - Total courses in UI: ${_allCourses.length}');
        print('  - User courses in localStorage: ${_userCourses.length}');
      }
    } catch (e) {
      print('✗ Error loading data: $e');
      
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load data: $e';
        });
      }
    }
  }

  Future<void> _addCourse() async {
    print('=== Adding new course ===');

    final newCourse = Course(
      id: DateTime.now().millisecondsSinceEpoch,
      birim: 'Kültür İşleri',
      altBirim: 'Dr.Kadir Topbaş Kültür Sanat Merkezi',
      donem: 'Cemil Meriç Kültür Sanat Sezonu',
      brans: 'Sanat Kursları',
      alan: 'El Sanatları',
      ders: 'Test Course ${DateTime.now().second}',
      derslik: 'Atölye',
      cinsiyet: 'Karma',
      egitmen: 'Test Instructor',
      sartlar: 'Yok',
    );

    // CRITICAL: Use DataMergeService to add user course
    // This saves to localStorage only
    DataMergeService.addUserCourse(newCourse, _userCourses);
    
    // Update local state
    setState(() {
      _userCourses.add(newCourse); // Add to user courses
      _allCourses.add(newCourse); // Add to merged list
    });

    // Show success message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added: ${newCourse.ders}'),
          backgroundColor: Colors.green,
        ),
      );
    }

    print('✓ Course added to localStorage and UI');
  }

  Future<void> _removeCourse(int courseId) async {
    print('=== Removing course: $courseId ===');

    final isUserCourse = _userCourses.any((c) => c.id == courseId);
    
    if (isUserCourse) {
      DataMergeService.removeUserCourse(courseId, _userCourses);
      
      setState(() {
        _userCourses.removeWhere((c) => c.id == courseId);
        _allCourses.removeWhere((c) => c.id == courseId);
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('User course removed'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      
      print('✓ User course removed from localStorage and UI');
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot remove default course'),
            backgroundColor: Colors.red,
          ),
        );
      }
      
      print('✗ Cannot remove default JSON course');
    }
  }

  @override
  Widget build(BuildContext context) {
    print('=== Building widget ===');
    print('  - Total courses: ${_allCourses.length}');
    print('  - User courses: ${_userCourses.length}');
    print('  - Loading: $_isLoading');
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kurs Yönetim Sistemi'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAndMergeData,
            tooltip: 'Reload and merge data',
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
              onPressed: _loadAndMergeData,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_allCourses.isEmpty) {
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
          ],
        ),
      );
    }

    return Column(
      children: [
        // Stats header
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.blue[50],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text(
                    '${_allCourses.length}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text('Total Courses'),
                ],
              ),
              Column(
                children: [
                  Text(
                    '${_userCourses.length}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const Text('User Courses'),
                ],
              ),
              Column(
                children: [
                  Text(
                    '${_allCourses.length - _userCourses.length}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  const Text('Default Courses'),
                ],
              ),
            ],
          ),
        ),
        // Course list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _allCourses.length,
            itemBuilder: (context, index) {
              final course = _allCourses[index];
              final isUserCourse = _userCourses.any((c) => c.id == course.id);
              
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: isUserCourse ? Colors.green[50] : Colors.orange[50],
                child: ListTile(
                  title: Text(
                    course.ders,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${course.egitmen} • ${isUserCourse ? "User Course" : "Default Course"}',
                  ),
                  trailing: isUserCourse
                      ? IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeCourse(course.id),
                        )
                      : const Icon(Icons.lock, color: Colors.grey),
                  leading: CircleAvatar(
                    backgroundColor: isUserCourse ? Colors.green : Colors.orange,
                    child: Text('${index + 1}'),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

 