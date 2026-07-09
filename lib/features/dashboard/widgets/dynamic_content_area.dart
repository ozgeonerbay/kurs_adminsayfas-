import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kurs_yonetim_sistemi/core/theme/app_theme.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/models/nav_node.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/providers/entity_data_provider.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/providers/navigation_provider.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/widgets/content/active_courses_page.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/widgets/content/course_reports_page.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/widgets/content/entity_list_page.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/widgets/content/filter_content_page.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/widgets/content/new_course_page.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/widgets/content/rules_form_page.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/widgets/content/sartlar_management_page.dart';

class DynamicContentArea extends ConsumerWidget {
  const DynamicContentArea({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedAsync = ref.watch(selectedNodeProvider);
    final breadcrumbsAsync = ref.watch(breadcrumbProvider);

    return selectedAsync.when(
      data: (selected) {
        if (selected == null || selected.contentKind == null) {
          return const Center(child: Text('Sol menüden bir modül seçiniz.'));
        }

        return breadcrumbsAsync.when(
          data: (breadcrumbs) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ContentHeader(breadcrumbs: breadcrumbs, selected: selected),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: _buildPage(selected),
                ),
              ),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => const Center(
            child: Icon(Icons.error_outline, color: Colors.red),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => const Center(
        child: Icon(Icons.error_outline, color: Colors.red),
      ),
    );
  }

  Widget _buildPage(NavNode node) {
    switch (node.contentKind!) {
      case NavContentKind.mudurler:
        return EntityListPage(
          title: 'Müdürler',
          subtitle: 'Müdür kayıtlarını yönetin',
          icon: Icons.supervisor_account_outlined,
          provider: mudurlerProvider,
        );

      case NavContentKind.birimler:
        return EntityListPage(
          title: 'Birimler',
          subtitle: 'Ana birim tanımları',
          icon: Icons.business_outlined,
          provider: birimlerProvider,
        );

      case NavContentKind.altBirimler:
        return EntityListPage(
          title: 'Alt Birimler',
          subtitle: 'Merkez ve tesis tanımları',
          icon: Icons.location_city_outlined,
          provider: altBirimlerProvider,
        );

      case NavContentKind.donem:
        return EntityListPage(
          title: 'Dönem',
          subtitle: 'Sezon ve dönem tanımları',
          icon: Icons.date_range_outlined,
          provider: donemlerProvider,
        );

      case NavContentKind.brans:
        return EntityListPage(
          title: 'Branş',
          subtitle: 'Branş listesi — yeni branş ekleyebilirsiniz',
          icon: Icons.category_outlined,
          provider: branslarProvider,
        );

      case NavContentKind.alan:
        return EntityListPage(
          title: 'Alan (Alt branşlar)',
          subtitle: 'Alt branş ve alan tanımları',
          icon: Icons.layers_outlined,
          provider: alanlarProvider,
        );

      case NavContentKind.dersler:
        return EntityListPage(
          title: 'Dersler',
          subtitle: 'Ders ve atölye listesi',
          icon: Icons.menu_book_outlined,
          provider: derslerProvider,
        );

      case NavContentKind.filterCinsiyet:
      case NavContentKind.filterEgitmen:
      case NavContentKind.filterKursiyer:
      case NavContentKind.filterSeviye:
      case NavContentKind.filterSartlar:
        return FilterContentPage(filterKind: node.contentKind!);

      case NavContentKind.siniflarDerslikler:
        return EntityListPage(
          title: 'Sınıflar / Derslikler',
          subtitle: 'Sınıf ve derslik tanımları',
          icon: Icons.meeting_room_outlined,
          provider: siniflarProvider,
        );

      case NavContentKind.kurallar:
        return EntityListPage(
          title: 'Kurallar',
          subtitle: 'Kurallar tanımları',
          icon: Icons.rule,
          provider: kurallarProvider,
        );

      case NavContentKind.aktifKurslar:
        return const ActiveCoursesPage();

      case NavContentKind.kursRaporlari:
        return const CourseReportsPage();

      case NavContentKind.yeniKursOlustur:
        return const NewCoursePage();
    }
  }
}

class _ContentHeader extends StatelessWidget {
  final List<NavNode> breadcrumbs;
  final NavNode selected;

  const _ContentHeader({
    required this.breadcrumbs,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: const BoxDecoration(
        color: AppTheme.cardBg,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 4,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < breadcrumbs.length; i++) ...[
                if (i > 0)
                  const Icon(Icons.chevron_right,
                      size: 16, color: AppTheme.textSecondary),
                Text(
                  breadcrumbs[i].title,
                  style: TextStyle(
                    fontSize: 13,
                    color: i == breadcrumbs.length - 1
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                    fontWeight: i == breadcrumbs.length - 1
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(selected.icon, color: AppTheme.primary, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selected.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (selected.description.isNotEmpty)
                      Text(
                        selected.description,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
