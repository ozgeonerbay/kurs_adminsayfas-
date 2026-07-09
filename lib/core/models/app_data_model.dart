import 'dart:convert';

class AppDataModel {
  final AppConstantsData appConstants;
  final UiTextsData uiTexts;
  final MenuConfigData menuConfig;
  final NavigationTreeData navigationTree;
  final MockCourseDataModel mockCourseData;

  AppDataModel({
    required this.appConstants,
    required this.uiTexts,
    required this.menuConfig,
    required this.navigationTree,
    required this.mockCourseData,
  });

  factory AppDataModel.fromJson(Map<String, dynamic> json) {
    return AppDataModel(
      appConstants: AppConstantsData.fromJson(json['appConstants']),
      uiTexts: UiTextsData.fromJson(json['uiTexts']),
      menuConfig: MenuConfigData.fromJson(json['menuConfig']),
      navigationTree: NavigationTreeData.fromJson(json['navigationTree']),
      mockCourseData: MockCourseDataModel.fromJson(json['mockCourseData']),
    );
  }

  static Future<AppDataModel> loadFromJson(String jsonString) {
    final Map<String, dynamic> json = jsonDecode(jsonString);
    return Future.value(AppDataModel.fromJson(json));
  }
}

class AppConstantsData {
  final List<String> solMenuBasliklari;
  final List<String> donemler;
  final Map<String, List<String>> birimVerileri;
  final Map<String, Map<String, List<String>>> bransVerileri;

  AppConstantsData({
    required this.solMenuBasliklari,
    required this.donemler,
    required this.birimVerileri,
    required this.bransVerileri,
  });

  factory AppConstantsData.fromJson(Map<String, dynamic> json) {
    return AppConstantsData(
      solMenuBasliklari: List<String>.from(json['solMenuBasliklari']),
      donemler: List<String>.from(json['donemler']),
      birimVerileri: Map<String, List<String>>.from(
        json['birimVerileri'].map((key, value) => 
          MapEntry(key, List<String>.from(value)))
      ),
      bransVerileri: Map<String, Map<String, List<String>>>.from(
        json['bransVerileri'].map((key, value) => 
          MapEntry(key, Map<String, List<String>>.from(
            value.map((k, v) => MapEntry(k, List<String>.from(v)))
          )))
      ),
    );
  }
}

class UiTextsData {
  final DashboardShellTexts dashboardShell;
  final CourseDefineViewTexts courseDefineView;
  final EntityListPageTexts entityListPage;
  final FilterContentPageTexts filterContentPage;
  final ActiveCoursesPageTexts activeCoursesPage;
  final NewCoursePageTexts newCoursePage;
  final RulesFormPageTexts rulesFormPage;

  UiTextsData({
    required this.dashboardShell,
    required this.courseDefineView,
    required this.entityListPage,
    required this.filterContentPage,
    required this.activeCoursesPage,
    required this.newCoursePage,
    required this.rulesFormPage,
  });

  factory UiTextsData.fromJson(Map<String, dynamic> json) {
    return UiTextsData(
      dashboardShell: DashboardShellTexts.fromJson(json['dashboardShell']),
      courseDefineView: CourseDefineViewTexts.fromJson(json['courseDefineView']),
      entityListPage: EntityListPageTexts.fromJson(json['entityListPage']),
      filterContentPage: FilterContentPageTexts.fromJson(json['filterContentPage']),
      activeCoursesPage: ActiveCoursesPageTexts.fromJson(json['activeCoursesPage']),
      newCoursePage: NewCoursePageTexts.fromJson(json['newCoursePage']),
      rulesFormPage: RulesFormPageTexts.fromJson(json['rulesFormPage']),
    );
  }
}

class DashboardShellTexts {
  final String appBarTitle;

  DashboardShellTexts({required this.appBarTitle});

  factory DashboardShellTexts.fromJson(Map<String, dynamic> json) {
    return DashboardShellTexts(appBarTitle: json['appBarTitle']);
  }
}

class CourseDefineViewTexts {
  final String formTitle;
  final String birimLabel;
  final String birimValidation;
  final String altBirimLabel;
  final String altBirimValidation;
  final String donemLabel;
  final String donemValidation;
  final String bransLabel;
  final String bransValidation;
  final String alanLabel;
  final String alanValidation;
  final String dersLabel;
  final String dersValidation;
  final String derslikLabel;
  final String derslikValidation;
  final String egitmenLabel;
  final String egitmenValidation;
  final String sartlarLabel;
  final String cinsiyetLabel;
  final String saveButtonText;
  final String successMessage;
  final List<String> cinsiyetOptions;

  CourseDefineViewTexts({
    required this.formTitle,
    required this.birimLabel,
    required this.birimValidation,
    required this.altBirimLabel,
    required this.altBirimValidation,
    required this.donemLabel,
    required this.donemValidation,
    required this.bransLabel,
    required this.bransValidation,
    required this.alanLabel,
    required this.alanValidation,
    required this.dersLabel,
    required this.dersValidation,
    required this.derslikLabel,
    required this.derslikValidation,
    required this.egitmenLabel,
    required this.egitmenValidation,
    required this.sartlarLabel,
    required this.cinsiyetLabel,
    required this.saveButtonText,
    required this.successMessage,
    required this.cinsiyetOptions,
  });

  factory CourseDefineViewTexts.fromJson(Map<String, dynamic> json) {
    return CourseDefineViewTexts(
      formTitle: json['formTitle'],
      birimLabel: json['birimLabel'],
      birimValidation: json['birimValidation'],
      altBirimLabel: json['altBirimLabel'],
      altBirimValidation: json['altBirimValidation'],
      donemLabel: json['donemLabel'],
      donemValidation: json['donemValidation'],
      bransLabel: json['bransLabel'],
      bransValidation: json['bransValidation'],
      alanLabel: json['alanLabel'],
      alanValidation: json['alanValidation'],
      dersLabel: json['dersLabel'],
      dersValidation: json['dersValidation'],
      derslikLabel: json['derslikLabel'],
      derslikValidation: json['derslikValidation'],
      egitmenLabel: json['egitmenLabel'],
      egitmenValidation: json['egitmenValidation'],
      sartlarLabel: json['sartlarLabel'],
      cinsiyetLabel: json['cinsiyetLabel'],
      saveButtonText: json['saveButtonText'],
      successMessage: json['successMessage'],
      cinsiyetOptions: List<String>.from(json['cinsiyetOptions']),
    );
  }
}

class EntityListPageTexts {
  final String emptyMessage;
  final String addButton;
  final String addDialogTitle;
  final String cancelButton;
  final String saveButton;

  EntityListPageTexts({
    required this.emptyMessage,
    required this.addButton,
    required this.addDialogTitle,
    required this.cancelButton,
    required this.saveButton,
  });

  factory EntityListPageTexts.fromJson(Map<String, dynamic> json) {
    return EntityListPageTexts(
      emptyMessage: json['emptyMessage'],
      addButton: json['addButton'],
      addDialogTitle: json['addDialogTitle'],
      cancelButton: json['cancelButton'],
      saveButton: json['saveButton'],
    );
  }
}

class FilterContentPageTexts {
  final String recordCount;
  final Map<String, String> filterTitles;
  final List<String> seviyeOptions;
  final String kursiyerPlaceholder;

  FilterContentPageTexts({
    required this.recordCount,
    required this.filterTitles,
    required this.seviyeOptions,
    required this.kursiyerPlaceholder,
  });

  factory FilterContentPageTexts.fromJson(Map<String, dynamic> json) {
    return FilterContentPageTexts(
      recordCount: json['recordCount'],
      filterTitles: Map<String, String>.from(json['filterTitles']),
      seviyeOptions: List<String>.from(json['seviyeOptions']),
      kursiyerPlaceholder: json['kursiyerPlaceholder'],
    );
  }
}

class ActiveCoursesPageTexts {
  final String title;
  final String subtitle;
  final String subtitleSuffix;
  final String emptyMessage;
  final TableHeaders tableHeaders;

  ActiveCoursesPageTexts({
    required this.title,
    required this.subtitle,
    required this.subtitleSuffix,
    required this.emptyMessage,
    required this.tableHeaders,
  });

  factory ActiveCoursesPageTexts.fromJson(Map<String, dynamic> json) {
    return ActiveCoursesPageTexts(
      title: json['title'],
      subtitle: json['subtitle'],
      subtitleSuffix: json['subtitleSuffix'],
      emptyMessage: json['emptyMessage'],
      tableHeaders: TableHeaders.fromJson(json['tableHeaders']),
    );
  }
}

class TableHeaders {
  final String ders;
  final String birim;
  final String altBirim;
  final String donem;
  final String egitmen;
  final String derslik;
  final String cinsiyet;

  TableHeaders({
    required this.ders,
    required this.birim,
    required this.altBirim,
    required this.donem,
    required this.egitmen,
    required this.derslik,
    required this.cinsiyet,
  });

  factory TableHeaders.fromJson(Map<String, dynamic> json) {
    return TableHeaders(
      ders: json['ders'],
      birim: json['birim'],
      altBirim: json['altBirim'],
      donem: json['donem'],
      egitmen: json['egitmen'],
      derslik: json['derslik'],
      cinsiyet: json['cinsiyet'],
    );
  }
}

class NewCoursePageTexts {
  final String successMessage;

  NewCoursePageTexts({required this.successMessage});

  factory NewCoursePageTexts.fromJson(Map<String, dynamic> json) {
    return NewCoursePageTexts(successMessage: json['successMessage']);
  }
}

class RulesFormPageTexts {
  final List<String> cinsiyetOptions;
  final List<String> seviyeOptions;
  final String minYasLabel;
  final String minYasValidation;
  final String invalidNumber;
  final String maxYasLabel;
  final String maxYasValidation;
  final String maxYasLessThanMin;
  final String kontenjanLabel;
  final String kontenjanValidation;
  final String invalidKontenjan;
  final String cinsiyetLabel;
  final String seviyeLabel;
  final String aciklamaLabel;
  final String aktifPasifLabel;
  final String aktifStatus;
  final String pasifStatus;
  final String saveButton;
  final String successMessage;

  RulesFormPageTexts({
    required this.cinsiyetOptions,
    required this.seviyeOptions,
    required this.minYasLabel,
    required this.minYasValidation,
    required this.invalidNumber,
    required this.maxYasLabel,
    required this.maxYasValidation,
    required this.maxYasLessThanMin,
    required this.kontenjanLabel,
    required this.kontenjanValidation,
    required this.invalidKontenjan,
    required this.cinsiyetLabel,
    required this.seviyeLabel,
    required this.aciklamaLabel,
    required this.aktifPasifLabel,
    required this.aktifStatus,
    required this.pasifStatus,
    required this.saveButton,
    required this.successMessage,
  });

  factory RulesFormPageTexts.fromJson(Map<String, dynamic> json) {
    return RulesFormPageTexts(
      cinsiyetOptions: List<String>.from(json['cinsiyetOptions']),
      seviyeOptions: List<String>.from(json['seviyeOptions']),
      minYasLabel: json['minYasLabel'],
      minYasValidation: json['minYasValidation'],
      invalidNumber: json['invalidNumber'],
      maxYasLabel: json['maxYasLabel'],
      maxYasValidation: json['maxYasValidation'],
      maxYasLessThanMin: json['maxYasLessThanMin'],
      kontenjanLabel: json['kontenjanLabel'],
      kontenjanValidation: json['kontenjanValidation'],
      invalidKontenjan: json['invalidKontenjan'],
      cinsiyetLabel: json['cinsiyetLabel'],
      seviyeLabel: json['seviyeLabel'],
      aciklamaLabel: json['aciklamaLabel'],
      aktifPasifLabel: json['aktifPasifLabel'],
      aktifStatus: json['aktifStatus'],
      pasifStatus: json['pasifStatus'],
      saveButton: json['saveButton'],
      successMessage: json['successMessage'],
    );
  }
}

class MenuConfigData {
  final List<MenuSectionData> sections;

  MenuConfigData({required this.sections});

  factory MenuConfigData.fromJson(Map<String, dynamic> json) {
    return MenuConfigData(
      sections: (json['sections'] as List)
          .map((section) => MenuSectionData.fromJson(section))
          .toList(),
    );
  }
}

class MenuSectionData {
  final String? label;
  final List<MenuItemData> items;

  MenuSectionData({this.label, required this.items});

  factory MenuSectionData.fromJson(Map<String, dynamic> json) {
    return MenuSectionData(
      label: json['label'],
      items: (json['items'] as List)
          .map((item) => MenuItemData.fromJson(item))
          .toList(),
    );
  }
}

class MenuItemData {
  final String id;
  final String title;
  final String? type;
  final String description;

  MenuItemData({
    required this.id,
    required this.title,
    this.type,
    required this.description,
  });

  factory MenuItemData.fromJson(Map<String, dynamic> json) {
    return MenuItemData(
      id: json['id'],
      title: json['title'],
      type: json['type'],
      description: json['description'],
    );
  }
}

class NavigationTreeData {
  final List<NavigationNode> nodes;

  NavigationTreeData({required this.nodes});

  factory NavigationTreeData.fromJson(Map<String, dynamic> json) {
    return NavigationTreeData(
      nodes: (json['nodes'] as List)
          .map((node) => NavigationNode.fromJson(node))
          .toList(),
    );
  }
}

class NavigationNode {
  final String id;
  final String title;
  final bool isSectionRoot;
  final String description;
  final List<NavigationNode>? children;

  NavigationNode({
    required this.id,
    required this.title,
    required this.isSectionRoot,
    required this.description,
    this.children,
  });

  factory NavigationNode.fromJson(Map<String, dynamic> json) {
    return NavigationNode(
      id: json['id'],
      title: json['title'],
      isSectionRoot: json['isSectionRoot'] ?? false,
      description: json['description'],
      children: json['children'] != null
          ? (json['children'] as List)
              .map((child) => NavigationNode.fromJson(child))
              .toList()
          : null,
    );
  }
}

class MockCourseDataModel {
  final List<Map<String, dynamic>> initialCourses;

  MockCourseDataModel({required this.initialCourses});

  factory MockCourseDataModel.fromJson(Map<String, dynamic> json) {
    return MockCourseDataModel(
      initialCourses: List<Map<String, dynamic>>.from(json['initialCourses']),
    );
  }
}
