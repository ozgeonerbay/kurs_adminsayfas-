import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';
import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';
import 'package:kurs_yonetim_sistemi/core/theme/app_theme.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/models/course_model.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/providers/course_provider.dart';

class ActiveCoursesPage extends ConsumerWidget {
  const ActiveCoursesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(courseListProvider);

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

        final texts = snapshot.data!.uiTexts.activeCoursesPage;

        return Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Icon(Icons.table_chart_outlined, color: AppTheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            texts.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${texts.subtitle}${courses.length}${texts.subtitleSuffix}',
                            style: const TextStyle(color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: courses.isEmpty
                    ? Center(child: Text(texts.emptyMessage))
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SingleChildScrollView(
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(
                              AppTheme.primary.withValues(alpha: 0.06),
                            ),
                            columns: [
                              DataColumn(label: Text(texts.tableHeaders.ders)),
                              DataColumn(label: Text(texts.tableHeaders.birim)),
                              DataColumn(label: Text(texts.tableHeaders.altBirim)),
                              DataColumn(label: Text(texts.tableHeaders.donem)),
                              DataColumn(label: Text(texts.tableHeaders.egitmen)),
                              DataColumn(label: Text(texts.tableHeaders.derslik)),
                              DataColumn(label: Text(texts.tableHeaders.cinsiyet)),
                            ],
                            rows: courses.map((course) => _buildRow(course, texts)).toList(),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  DataRow _buildRow(CourseModel course, ActiveCoursesPageTexts texts) {
    return DataRow(
      cells: [
        DataCell(Text(course.ders, style: const TextStyle(fontWeight: FontWeight.w600))),
        DataCell(Text(course.birim)),
        DataCell(Text(course.altBirim)),
        DataCell(Text(course.donem)),
        DataCell(Text(course.egitmen)),
        DataCell(Text(course.derslik)),
        DataCell(
          Chip(
            label: Text(course.cinsiyet, style: const TextStyle(fontSize: 11)),
            visualDensity: VisualDensity.compact,
          ),
        ),
      ],
    );
  }
}
