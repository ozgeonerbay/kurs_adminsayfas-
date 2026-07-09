import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/views/course_define_view.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/data/navigation_tree.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/providers/course_provider.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/providers/navigation_provider.dart';

class NewCoursePage extends ConsumerWidget {
  const NewCoursePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CourseDefineView(
      onCourseSaved: (course) async {
        ref.read(courseListProvider.notifier).addCourse(course);
        final aktifNode = await NavigationTree.findById('aktif_kurslar');
        if (aktifNode != null) {
          await ref.read(navigationProvider.notifier).onNodeTap(aktifNode);
        }
        final data = await DataService.loadAppData();
        final texts = data.uiTexts.newCoursePage;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(texts.successMessage),
            backgroundColor: Colors.green,
          ),
        );
      },
    );
  }
}
