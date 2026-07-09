import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/data/mock_course_data.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/models/course_model.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/utils/course_filter.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/views/course_define_view.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/widgets/app_sidebar.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/widgets/app_top_bar.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/widgets/course_list_table.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/widgets/module_detail_panel.dart';

class CourseListView extends StatefulWidget {
  const CourseListView({super.key});

  @override
  State<CourseListView> createState() => _CourseListViewState();
}

class _CourseListViewState extends State<CourseListView> {
  String _aktifSekmeAdi = 'Kurs Tanımlama (Yeni)';
  CourseModel? _seciliKurs;
  List<CourseModel> _tumKurslar = [];

  @override
  void initState() {
    super.initState();
    _aktifSekmeAdi = 'Kurs Tanımlama (Yeni)';
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    try {
      final courses = await MockCourseData.initialCourses();
      print('Toplam kurs yüklendi: ${courses.length}');
      for (var course in courses) {
        print('Kurs: ${course.ders} (ID: ${course.id})');
      }
      if (mounted) {
        setState(() {
          _tumKurslar = courses;
        });
      }
    } catch (e) {
      print('Kurs yükleme hatası: $e');
    }
  }

  void _onMenuSelected(String title) {
    setState(() {
      _aktifSekmeAdi = title;
      _seciliKurs = null;
    });
  }

  void _onCourseSelected(CourseModel course) {
    setState(() => _seciliKurs = course);
  }

  List<CourseModel> get _filtrelenmisKurslar =>
      CourseFilter.filterByTitle(_tumKurslar, _aktifSekmeAdi);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            activeTitle: _aktifSekmeAdi,
            onItemSelected: _onMenuSelected,
          ),
          Expanded(child: _buildMainContent()),
          ModuleDetailPanel(
            activeTitle: _aktifSekmeAdi,
            filteredCourses: _filtrelenmisKurslar,
            selectedCourse: _seciliKurs,
            onCloseCourse: () => setState(() => _seciliKurs = null),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Container(
      color: const Color(0xFFF8FAFC),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTopBar(
            activeTitle: _aktifSekmeAdi,
            onExportJson: _showJsonModelDialog,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _buildCenterContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterContent() {
    if (_aktifSekmeAdi == 'Kurs Tanımlama (Yeni)') {
      return CourseDefineView(
        onCourseSaved: (yeniKurs) async {
          try {
            await MockCourseData.addCourse(yeniKurs);
            print('Kurs localStorage\'a kaydedildi: ${yeniKurs.ders}');
          } catch (e) {
            print('Kurs kaydetme hatası: $e');
          }
          setState(() {
            _tumKurslar.add(yeniKurs);
            _aktifSekmeAdi = 'Kur Filtrelemesi';
            _seciliKurs = yeniKurs;
          });
        },
      );
    }

    return CourseListTable(
      courses: _filtrelenmisKurslar,
      selectedCourse: _seciliKurs,
      onCourseSelected: _onCourseSelected,
    );
  }

  void _showJsonModelDialog() {
    final jsonList = _tumKurslar.map((k) => k.toMap()).toList();
    final jsonOutput = const JsonEncoder.withIndent('  ').convert(jsonList);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Canlı Sistem JSON Veri Entegrasyonu'),
        content: Container(
          width: 600,
          constraints: const BoxConstraints(maxHeight: 400),
          padding: const EdgeInsets.all(12),
          color: const Color(0xFF0F172A),
          child: SingleChildScrollView(
            child: Text(
              jsonOutput,
              style: const TextStyle(
                fontFamily: 'monospace',
                color: Color(0xFF38BDF8),
                fontSize: 13,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }
}
