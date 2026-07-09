import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';
import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';
import 'package:kurs_yonetim_sistemi/core/theme/app_theme.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/models/course_model.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/widgets/course_list_table.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/models/nav_node.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/providers/course_provider.dart';

class FilterContentPage extends ConsumerWidget {
  final NavContentKind filterKind;

  const FilterContentPage({super.key, required this.filterKind});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(courseListProvider);
    final selected = ref.watch(selectedCourseProvider);
    final filtered = _applyFilter(courses);
    final filterValues = _uniqueFilterValues(courses);

    return FutureBuilder<AppDataModel>(
      future: DataService.loadAppData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  'Veri yüklenirken hata oluştu',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        final texts = snapshot.data!.uiTexts.filterContentPage;
        final title = _getTitle(texts);

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${filtered.length}${texts.recordCount}',
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                    if (filterValues.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: filterValues
                            .map(
                              (v) => Chip(
                                label: Text(v),
                                backgroundColor:
                                    AppTheme.primary.withValues(alpha: 0.08),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: CourseListTable(
                    courses: filtered,
                    selectedCourse: selected,
                    onCourseSelected: (course) {
                      ref.read(selectedCourseProvider.notifier).state = course;
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getTitle(FilterContentPageTexts texts) => switch (filterKind) {
        NavContentKind.filterCinsiyet => texts.filterTitles['filterCinsiyet']!,
        NavContentKind.filterEgitmen => texts.filterTitles['filterEgitmen']!,
        NavContentKind.filterKursiyer => texts.filterTitles['filterKursiyer']!,
        NavContentKind.filterSeviye => texts.filterTitles['filterSeviye']!,
        _ => texts.filterTitles['default']!,
      };

  List<CourseModel> _applyFilter(List<CourseModel> courses) => courses;

  List<String> _uniqueFilterValues(List<CourseModel> courses) {
    return switch (filterKind) {
      NavContentKind.filterCinsiyet =>
        courses.map((c) => c.cinsiyet).toSet().toList(),
      NavContentKind.filterEgitmen =>
        courses.map((c) => c.egitmen).toSet().toList(),
      NavContentKind.filterKursiyer => const ['Kayıt bekleniyor'],
      NavContentKind.filterSeviye => const ['Başlangıç', 'Orta', 'İleri'],
      _ => [],
    };
  }
}
