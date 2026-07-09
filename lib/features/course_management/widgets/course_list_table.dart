import 'package:flutter/material.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/models/course_model.dart';

class CourseListTable extends StatelessWidget {
  final List<CourseModel> courses;
  final CourseModel? selectedCourse;
  final ValueChanged<CourseModel> onCourseSelected;

  const CourseListTable({
    super.key,
    required this.courses,
    required this.selectedCourse,
    required this.onCourseSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: courses.isEmpty
            ? const Center(
                child: Text(
                  'Bu kritere ait aktif kurs kaydı bulunmamaktadır.',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            : ListView.separated(
                itemCount: courses.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final course = courses[index];
                  final isSelected = selectedCourse?.id == course.id;

                  return Material(
                    color: isSelected
                        ? Colors.blue.withValues(alpha: 0.08)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => onCourseSelected(course),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? Colors.blue
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSelected
                                ? Colors.blue
                                : const Color(0xFF1E293B),
                            child: Text(
                              course.ders.characters.first.toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            '${course.ders} (${course.derslik})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${course.birim} → ${course.altBirim}\n'
                            'Eğitmen: ${course.egitmen} | Dönem: ${course.donem}',
                          ),
                          trailing: Chip(label: Text(course.cinsiyet)),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
