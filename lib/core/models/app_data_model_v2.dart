import 'dart:convert';

class AppDataModelV2 {
  final MetaData meta;
  final SystemConfig system;
  final Organizations organizations;
  final Departments departments;
  final Academic academic;
  final Curriculum curriculum;
  final Facilities facilities;
  final Roles roles;
  final Permissions permissions;
  final UIConfig ui;
  final Localization localization;
  final Settings settings;
  final AuditConfig audit;

  AppDataModelV2({
    required this.meta,
    required this.system,
    required this.organizations,
    required this.departments,
    required this.academic,
    required this.curriculum,
    required this.facilities,
    required this.roles,
    required this.permissions,
    required this.ui,
    required this.localization,
    required this.settings,
    required this.audit,
  });

  factory AppDataModelV2.fromJson(Map<String, dynamic> json) {
    return AppDataModelV2(
      meta: MetaData.fromJson(json['_meta']),
      system: SystemConfig.fromJson(json['system']),
      organizations: Organizations.fromJson(json['organizations']),
      departments: Departments.fromJson(json['departments']),
      academic: Academic.fromJson(json['academic']),
      curriculum: Curriculum.fromJson(json['curriculum']),
      facilities: Facilities.fromJson(json['facilities']),
      roles: Roles.fromJson(json['roles']),
      permissions: Permissions.fromJson(json['permissions']),
      ui: UIConfig.fromJson(json['ui']),
      localization: Localization.fromJson(json['localization']),
      settings: Settings.fromJson(json['settings']),
      audit: AuditConfig.fromJson(json['audit']),
    );
  }

  static Future<AppDataModelV2> loadFromJson(String jsonString) {
    final Map<String, dynamic> json = jsonDecode(jsonString);
    return Future.value(AppDataModelV2.fromJson(json));
  }
}

class MetaData {
  final String version;
  final String schemaVersion;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String migratedFrom;
  final String environment;
  final String description;
  final String license;
  final String author;

  MetaData({
    required this.version,
    required this.schemaVersion,
    required this.createdAt,
    required this.updatedAt,
    required this.migratedFrom,
    required this.environment,
    required this.description,
    required this.license,
    required this.author,
  });

  factory MetaData.fromJson(Map<String, dynamic> json) {
    return MetaData(
      version: json['version'],
      schemaVersion: json['schemaVersion'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      migratedFrom: json['migratedFrom'],
      environment: json['environment'],
      description: json['description'],
      license: json['license'],
      author: json['author'],
    );
  }
}

class SystemConfig {
  final String id;
  final String name;
  final String shortName;
  final String domain;
  final String timezone;
  final String locale;
  final String currency;
  final List<String> supportedLocales;
  final String defaultLocale;
  final SystemFeatures features;

  SystemConfig({
    required this.id,
    required this.name,
    required this.shortName,
    required this.domain,
    required this.timezone,
    required this.locale,
    required this.currency,
    required this.supportedLocales,
    required this.defaultLocale,
    required this.features,
  });

  factory SystemConfig.fromJson(Map<String, dynamic> json) {
    return SystemConfig(
      id: json['id'],
      name: json['name'],
      shortName: json['shortName'],
      domain: json['domain'],
      timezone: json['timezone'],
      locale: json['locale'],
      currency: json['currency'],
      supportedLocales: List<String>.from(json['supportedLocales']),
      defaultLocale: json['defaultLocale'],
      features: SystemFeatures.fromJson(json['features']),
    );
  }
}

class SystemFeatures {
  final bool multiLanguage;
  final bool rbac;
  final bool auditLog;
  final bool versioning;
  final bool caching;

  SystemFeatures({
    required this.multiLanguage,
    required this.rbac,
    required this.auditLog,
    required this.versioning,
    required this.caching,
  });

  factory SystemFeatures.fromJson(Map<String, dynamic> json) {
    return SystemFeatures(
      multiLanguage: json['multiLanguage'],
      rbac: json['rbac'],
      auditLog: json['auditLog'],
      versioning: json['versioning'],
      caching: json['caching'],
    );
  }
}

class Organizations {
  final OrganizationData main;

  Organizations({required this.main});

  factory Organizations.fromJson(Map<String, dynamic> json) {
    return Organizations(
      main: OrganizationData.fromJson(json['main']),
    );
  }
}

class OrganizationData {
  final String id;
  final String name;
  final String type;
  final String code;
  final bool isActive;
  final OrganizationSettings settings;

  OrganizationData({
    required this.id,
    required this.name,
    required this.type,
    required this.code,
    required this.isActive,
    required this.settings,
  });

  factory OrganizationData.fromJson(Map<String, dynamic> json) {
    return OrganizationData(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      code: json['code'],
      isActive: json['isActive'],
      settings: OrganizationSettings.fromJson(json['settings']),
    );
  }
}

class OrganizationSettings {
  final int maxCoursesPerInstructor;
  final int maxStudentsPerCourse;
  final int defaultSessionDuration;
  final bool allowWaitlist;

  OrganizationSettings({
    required this.maxCoursesPerInstructor,
    required this.maxStudentsPerCourse,
    required this.defaultSessionDuration,
    required this.allowWaitlist,
  });

  factory OrganizationSettings.fromJson(Map<String, dynamic> json) {
    return OrganizationSettings(
      maxCoursesPerInstructor: json['maxCoursesPerInstructor'],
      maxStudentsPerCourse: json['maxStudentsPerCourse'],
      defaultSessionDuration: json['defaultSessionDuration'],
      allowWaitlist: json['allowWaitlist'],
    );
  }
}

class Departments {
  final List<DepartmentHierarchy> hierarchy;
  final List<Unit> units;

  Departments({required this.hierarchy, required this.units});

  factory Departments.fromJson(Map<String, dynamic> json) {
    return Departments(
      hierarchy: (json['hierarchy'] as List)
          .map((e) => DepartmentHierarchy.fromJson(e))
          .toList(),
      units: (json['units'] as List).map((e) => Unit.fromJson(e)).toList(),
    );
  }
}

class DepartmentHierarchy {
  final String id;
  final String code;
  final String name;
  final String? parentId;
  final int level;
  final bool isActive;
  final DepartmentMetadata metadata;

  DepartmentHierarchy({
    required this.id,
    required this.code,
    required this.name,
    this.parentId,
    required this.level,
    required this.isActive,
    required this.metadata,
  });

  factory DepartmentHierarchy.fromJson(Map<String, dynamic> json) {
    return DepartmentHierarchy(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      parentId: json['parentId'],
      level: json['level'],
      isActive: json['isActive'],
      metadata: DepartmentMetadata.fromJson(json['metadata']),
    );
  }
}

class DepartmentMetadata {
  final String icon;
  final String color;
  final String description;

  DepartmentMetadata({
    required this.icon,
    required this.color,
    required this.description,
  });

  factory DepartmentMetadata.fromJson(Map<String, dynamic> json) {
    return DepartmentMetadata(
      icon: json['icon'],
      color: json['color'],
      description: json['description'],
    );
  }
}

class Unit {
  final String id;
  final String code;
  final String name;
  final String departmentId;
  final String type;
  final Address address;
  final Contact contact;
  final int capacity;
  final bool isActive;
  final List<String> facilities;

  Unit({
    required this.id,
    required this.code,
    required this.name,
    required this.departmentId,
    required this.type,
    required this.address,
    required this.contact,
    required this.capacity,
    required this.isActive,
    required this.facilities,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      departmentId: json['departmentId'],
      type: json['type'],
      address: Address.fromJson(json['address']),
      contact: Contact.fromJson(json['contact']),
      capacity: json['capacity'],
      isActive: json['isActive'],
      facilities: List<String>.from(json['facilities']),
    );
  }
}

class Address {
  final String street;
  final String city;
  final String district;
  final String postalCode;

  Address({
    required this.street,
    required this.city,
    required this.district,
    required this.postalCode,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: json['street'],
      city: json['city'],
      district: json['district'],
      postalCode: json['postalCode'],
    );
  }
}

class Contact {
  final String phone;
  final String email;

  Contact({required this.phone, required this.email});

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      phone: json['phone'],
      email: json['email'],
    );
  }
}

class Academic {
  final List<Season> seasons;

  Academic({required this.seasons});

  factory Academic.fromJson(Map<String, dynamic> json) {
    return Academic(
      seasons: (json['seasons'] as List)
          .map((e) => Season.fromJson(e))
          .toList(),
    );
  }
}

class Season {
  final String id;
  final String code;
  final String name;
  final String type;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final RegistrationPeriod registrationPeriod;

  Season({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.registrationPeriod,
  });

  factory Season.fromJson(Map<String, dynamic> json) {
    return Season(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      type: json['type'],
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      isActive: json['isActive'],
      registrationPeriod: RegistrationPeriod.fromJson(json['registrationPeriod']),
    );
  }
}

class RegistrationPeriod {
  final DateTime start;
  final DateTime end;

  RegistrationPeriod({required this.start, required this.end});

  factory RegistrationPeriod.fromJson(Map<String, dynamic> json) {
    return RegistrationPeriod(
      start: DateTime.parse(json['start']),
      end: DateTime.parse(json['end']),
    );
  }
}

class Curriculum {
  final List<Category> categories;

  Curriculum({required this.categories});

  factory Curriculum.fromJson(Map<String, dynamic> json) {
    return Curriculum(
      categories: (json['categories'] as List)
          .map((e) => Category.fromJson(e))
          .toList(),
    );
  }
}

class Category {
  final String id;
  final String code;
  final String name;
  final String nameEn;
  final int order;
  final bool isActive;
  final CategoryMetadata metadata;
  final List<Subcategory> subcategories;

  Category({
    required this.id,
    required this.code,
    required this.name,
    required this.nameEn,
    required this.order,
    required this.isActive,
    required this.metadata,
    required this.subcategories,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      nameEn: json['nameEn'],
      order: json['order'],
      isActive: json['isActive'],
      metadata: CategoryMetadata.fromJson(json['metadata']),
      subcategories: (json['subcategories'] as List)
          .map((e) => Subcategory.fromJson(e))
          .toList(),
    );
  }
}

class CategoryMetadata {
  final String icon;
  final String color;
  final String description;

  CategoryMetadata({
    required this.icon,
    required this.color,
    required this.description,
  });

  factory CategoryMetadata.fromJson(Map<String, dynamic> json) {
    return CategoryMetadata(
      icon: json['icon'],
      color: json['color'],
      description: json['description'],
    );
  }
}

class Subcategory {
  final String id;
  final String code;
  final String name;
  final String nameEn;
  final int order;
  final bool isActive;
  final List<Course> courses;

  Subcategory({
    required this.id,
    required this.code,
    required this.name,
    required this.nameEn,
    required this.order,
    required this.isActive,
    required this.courses,
  });

  factory Subcategory.fromJson(Map<String, dynamic> json) {
    return Subcategory(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      nameEn: json['nameEn'],
      order: json['order'],
      isActive: json['isActive'],
      courses: (json['courses'] as List)
          .map((e) => Course.fromJson(e))
          .toList(),
    );
  }
}

class Course {
  final String id;
  final String code;
  final String name;
  final String nameEn;
  final String level;
  final int duration;
  final int sessionCount;
  final int maxStudents;
  final List<String> prerequisites;
  final bool isActive;

  Course({
    required this.id,
    required this.code,
    required this.name,
    required this.nameEn,
    required this.level,
    required this.duration,
    required this.sessionCount,
    required this.maxStudents,
    required this.prerequisites,
    required this.isActive,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      nameEn: json['nameEn'],
      level: json['level'],
      duration: json['duration'],
      sessionCount: json['sessionCount'],
      maxStudents: json['maxStudents'],
      prerequisites: List<String>.from(json['prerequisites']),
      isActive: json['isActive'],
    );
  }
}

class Facilities {
  final List<Classroom> classrooms;

  Facilities({required this.classrooms});

  factory Facilities.fromJson(Map<String, dynamic> json) {
    return Facilities(
      classrooms: (json['classrooms'] as List)
          .map((e) => Classroom.fromJson(e))
          .toList(),
    );
  }
}

class Classroom {
  final String id;
  final String name;
  final String unitId;
  final String type;
  final int capacity;
  final List<String> equipment;
  final bool isActive;

  Classroom({
    required this.id,
    required this.name,
    required this.unitId,
    required this.type,
    required this.capacity,
    required this.equipment,
    required this.isActive,
  });

  factory Classroom.fromJson(Map<String, dynamic> json) {
    return Classroom(
      id: json['id'],
      name: json['name'],
      unitId: json['unitId'],
      type: json['type'],
      capacity: json['capacity'],
      equipment: List<String>.from(json['equipment']),
      isActive: json['isActive'],
    );
  }
}

class Roles {
  final List<RoleDefinition> definitions;

  Roles({required this.definitions});

  factory Roles.fromJson(Map<String, dynamic> json) {
    return Roles(
      definitions: (json['definitions'] as List)
          .map((e) => RoleDefinition.fromJson(e))
          .toList(),
    );
  }
}

class RoleDefinition {
  final String id;
  final String name;
  final String nameTr;
  final int level;
  final List<String> permissions;
  final String description;

  RoleDefinition({
    required this.id,
    required this.name,
    required this.nameTr,
    required this.level,
    required this.permissions,
    required this.description,
  });

  factory RoleDefinition.fromJson(Map<String, dynamic> json) {
    return RoleDefinition(
      id: json['id'],
      name: json['name'],
      nameTr: json['nameTr'],
      level: json['level'],
      permissions: List<String>.from(json['permissions']),
      description: json['description'],
    );
  }
}

class Permissions {
  final List<PermissionResource> resources;

  Permissions({required this.resources});

  factory Permissions.fromJson(Map<String, dynamic> json) {
    return Permissions(
      resources: (json['resources'] as List)
          .map((e) => PermissionResource.fromJson(e))
          .toList(),
    );
  }
}

class PermissionResource {
  final String id;
  final String name;
  final List<String> actions;

  PermissionResource({
    required this.id,
    required this.name,
    required this.actions,
  });

  factory PermissionResource.fromJson(Map<String, dynamic> json) {
    return PermissionResource(
      id: json['id'],
      name: json['name'],
      actions: List<String>.from(json['actions']),
    );
  }
}

class UIConfig {
  final UINavigation navigation;
  final UIMenu menu;

  UIConfig({required this.navigation, required this.menu});

  factory UIConfig.fromJson(Map<String, dynamic> json) {
    return UIConfig(
      navigation: UINavigation.fromJson(json['navigation']),
      menu: UIMenu.fromJson(json['menu']),
    );
  }
}

class UINavigation {
  final List<NavigationItem> main;

  UINavigation({required this.main});

  factory UINavigation.fromJson(Map<String, dynamic> json) {
    return UINavigation(
      main: (json['main'] as List)
          .map((e) => NavigationItem.fromJson(e))
          .toList(),
    );
  }
}

class NavigationItem {
  final String id;
  final String title;
  final String titleTr;
  final String icon;
  final String route;
  final int order;
  final List<String> roles;

  NavigationItem({
    required this.id,
    required this.title,
    required this.titleTr,
    required this.icon,
    required this.route,
    required this.order,
    required this.roles,
  });

  factory NavigationItem.fromJson(Map<String, dynamic> json) {
    return NavigationItem(
      id: json['id'],
      title: json['title'],
      titleTr: json['titleTr'],
      icon: json['icon'],
      route: json['route'],
      order: json['order'],
      roles: List<String>.from(json['roles']),
    );
  }
}

class UIMenu {
  final List<MenuSection> sections;

  UIMenu({required this.sections});

  factory UIMenu.fromJson(Map<String, dynamic> json) {
    return UIMenu(
      sections: (json['sections'] as List)
          .map((e) => MenuSection.fromJson(e))
          .toList(),
    );
  }
}

class MenuSection {
  final String id;
  final String label;
  final String labelTr;
  final int order;
  final List<MenuItem> items;

  MenuSection({
    required this.id,
    required this.label,
    required this.labelTr,
    required this.order,
    required this.items,
  });

  factory MenuSection.fromJson(Map<String, dynamic> json) {
    return MenuSection(
      id: json['id'],
      label: json['label'],
      labelTr: json['labelTr'],
      order: json['order'],
      items: (json['items'] as List).map((e) => MenuItem.fromJson(e)).toList(),
    );
  }
}

class MenuItem {
  final String id;
  final String title;
  final String titleTr;
  final String type;
  final String icon;
  final String route;
  final int order;
  final List<String>? children;

  MenuItem({
    required this.id,
    required this.title,
    required this.titleTr,
    required this.type,
    required this.icon,
    required this.route,
    required this.order,
    this.children,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'],
      title: json['title'],
      titleTr: json['titleTr'],
      type: json['type'],
      icon: json['icon'],
      route: json['route'],
      order: json['order'],
      children: json['children'] != null
          ? List<String>.from(json['children'])
          : null,
    );
  }
}

class Localization {
  final Map<String, LocaleData> locales;

  Localization({required this.locales});

  factory Localization.fromJson(Map<String, dynamic> json) {
    final locales = <String, LocaleData>{};
    json.forEach((key, value) {
      if (key != 'locales') {
        locales[key] = LocaleData.fromJson(value);
      }
    });
    return Localization(locales: locales);
  }
}

class LocaleData {
  final Map<String, dynamic> common;
  final Map<String, dynamic> validation;

  LocaleData({required this.common, required this.validation});

  factory LocaleData.fromJson(Map<String, dynamic> json) {
    return LocaleData(
      common: Map<String, dynamic>.from(json['common']),
      validation: Map<String, dynamic>.from(json['validation']),
    );
  }
}

class Settings {
  final CourseSettings course;
  final RegistrationSettings registration;
  final AttendanceSettings attendance;
  final GradingSettings grading;

  Settings({
    required this.course,
    required this.registration,
    required this.attendance,
    required this.grading,
  });

  factory Settings.fromJson(Map<String, dynamic> json) {
    return Settings(
      course: CourseSettings.fromJson(json['course']),
      registration: RegistrationSettings.fromJson(json['registration']),
      attendance: AttendanceSettings.fromJson(json['attendance']),
      grading: GradingSettings.fromJson(json['grading']),
    );
  }
}

class CourseSettings {
  final int defaultSessionDuration;
  final int maxSessionDuration;
  final int minSessionDuration;
  final int defaultCapacity;
  final int maxCapacity;
  final int minCapacity;
  final bool allowWaitlist;
  final int waitlistCapacity;
  final int minAgeDefault;
  final int maxAgeDefault;
  final bool requireParentalConsent;
  final int parentalConsentAge;

  CourseSettings({
    required this.defaultSessionDuration,
    required this.maxSessionDuration,
    required this.minSessionDuration,
    required this.defaultCapacity,
    required this.maxCapacity,
    required this.minCapacity,
    required this.allowWaitlist,
    required this.waitlistCapacity,
    required this.minAgeDefault,
    required this.maxAgeDefault,
    required this.requireParentalConsent,
    required this.parentalConsentAge,
  });

  factory CourseSettings.fromJson(Map<String, dynamic> json) {
    return CourseSettings(
      defaultSessionDuration: json['defaultSessionDuration'],
      maxSessionDuration: json['maxSessionDuration'],
      minSessionDuration: json['minSessionDuration'],
      defaultCapacity: json['defaultCapacity'],
      maxCapacity: json['maxCapacity'],
      minCapacity: json['minCapacity'],
      allowWaitlist: json['allowWaitlist'],
      waitlistCapacity: json['waitlistCapacity'],
      minAgeDefault: json['minAgeDefault'],
      maxAgeDefault: json['maxAgeDefault'],
      requireParentalConsent: json['requireParentalConsent'],
      parentalConsentAge: json['parentalConsentAge'],
    );
  }
}

class RegistrationSettings {
  final int openRegistrationDaysBefore;
  final int closeRegistrationDaysAfter;
  final bool allowLateRegistration;
  final int lateRegistrationFee;
  final RefundPolicy refundPolicy;

  RegistrationSettings({
    required this.openRegistrationDaysBefore,
    required this.closeRegistrationDaysAfter,
    required this.allowLateRegistration,
    required this.lateRegistrationFee,
    required this.refundPolicy,
  });

  factory RegistrationSettings.fromJson(Map<String, dynamic> json) {
    return RegistrationSettings(
      openRegistrationDaysBefore: json['openRegistrationDaysBefore'],
      closeRegistrationDaysAfter: json['closeRegistrationDaysAfter'],
      allowLateRegistration: json['allowLateRegistration'],
      lateRegistrationFee: json['lateRegistrationFee'],
      refundPolicy: RefundPolicy.fromJson(json['refundPolicy']),
    );
  }
}

class RefundPolicy {
  final int fullRefundDaysBefore;
  final int partialRefundDaysBefore;
  final int partialRefundPercentage;
  final int noRefundAfter;

  RefundPolicy({
    required this.fullRefundDaysBefore,
    required this.partialRefundDaysBefore,
    required this.partialRefundPercentage,
    required this.noRefundAfter,
  });

  factory RefundPolicy.fromJson(Map<String, dynamic> json) {
    return RefundPolicy(
      fullRefundDaysBefore: json['fullRefundDaysBefore'],
      partialRefundDaysBefore: json['partialRefundDaysBefore'],
      partialRefundPercentage: json['partialRefundPercentage'],
      noRefundAfter: json['noRefundAfter'],
    );
  }
}

class AttendanceSettings {
  final bool requireAttendance;
  final int minAttendancePercentage;
  final bool allowExcusedAbsence;
  final int maxExcusedAbsences;

  AttendanceSettings({
    required this.requireAttendance,
    required this.minAttendancePercentage,
    required this.allowExcusedAbsence,
    required this.maxExcusedAbsences,
  });

  factory AttendanceSettings.fromJson(Map<String, dynamic> json) {
    return AttendanceSettings(
      requireAttendance: json['requireAttendance'],
      minAttendancePercentage: json['minAttendancePercentage'],
      allowExcusedAbsence: json['allowExcusedAbsence'],
      maxExcusedAbsences: json['maxExcusedAbsences'],
    );
  }
}

class GradingSettings {
  final String scale;
  final int passingGrade;
  final int maxGrade;
  final int minGrade;
  final bool allowGradeAppeal;
  final int gradeAppealDays;

  GradingSettings({
    required this.scale,
    required this.passingGrade,
    required this.maxGrade,
    required this.minGrade,
    required this.allowGradeAppeal,
    required this.gradeAppealDays,
  });

  factory GradingSettings.fromJson(Map<String, dynamic> json) {
    return GradingSettings(
      scale: json['scale'],
      passingGrade: json['passingGrade'],
      maxGrade: json['maxGrade'],
      minGrade: json['minGrade'],
      allowGradeAppeal: json['allowGradeAppeal'],
      gradeAppealDays: json['gradeAppealDays'],
    );
  }
}

class AuditConfig {
  final bool enabled;
  final String logLevel;
  final int retentionDays;
  final List<String> events;

  AuditConfig({
    required this.enabled,
    required this.logLevel,
    required this.retentionDays,
    required this.events,
  });

  factory AuditConfig.fromJson(Map<String, dynamic> json) {
    return AuditConfig(
      enabled: json['enabled'],
      logLevel: json['logLevel'],
      retentionDays: json['retentionDays'],
      events: List<String>.from(json['events']),
    );
  }
}
