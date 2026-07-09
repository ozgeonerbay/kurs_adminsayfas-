import 'package:flutter/material.dart';
import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';
import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';
import 'package:kurs_yonetim_sistemi/core/theme/app_theme.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/widgets/dynamic_content_area.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/widgets/tree_sidebar.dart';

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const double _breakpoint = 960;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppDataModel>(
      future: DataService.loadAppData(),
      builder: (context, snapshot) {
        final appBarTitle = snapshot.hasData
            ? snapshot.data!.uiTexts.dashboardShell.appBarTitle
            : 'YS OTOMASYON';

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= _breakpoint;

            if (isWide) {
              return Scaffold(
                body: Row(
                  children: [
                    const TreeSidebar(),
                    const Expanded(child: DynamicContentArea()),
                  ],
                ),
              );
            }

            return Scaffold(
              key: _scaffoldKey,
              appBar: AppBar(
                title: Text(appBarTitle),
                backgroundColor: AppTheme.sidebarBg,
                foregroundColor: Colors.white,
              ),
              drawer: Drawer(
                width: 300,
                backgroundColor: AppTheme.sidebarBg,
                child: TreeSidebar(
                  onItemSelected: () => _scaffoldKey.currentState?.closeDrawer(),
                ),
              ),
              body: const DynamicContentArea(),
            );
          },
        );
      },
    );
  }
}
