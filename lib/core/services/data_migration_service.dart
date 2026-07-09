import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';
import 'package:kurs_yonetim_sistemi/core/models/app_data_model_v2.dart';

class DataMigrationService {
  static AppDataModelV2 migrateV1ToV2(AppDataModel v1Data) {
    return AppDataModelV2(
      meta: MetaData(
        version: '2.0.0',
        schemaVersion: '2020-12',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        migratedFrom: '1.0.0',
        environment: 'production',
        description: 'Kurs Yönetim Sistemi - Enterprise Data Model',
        license: 'MIT',
        author: 'Kurs Yönetim Sistemi Team',
      ),
      system: SystemConfig(
        id: 'kurs-yonetim-sistemi',
        name: 'Kurs Yönetim Sistemi',
        shortName: 'KYS',
        domain: 'kurs-yonetim-sistemi.com',
        timezone: 'Europe/Istanbul',
        locale: 'tr-TR',
        currency: 'TRY',
        supportedLocales: ['tr-TR', 'en-US'],
        defaultLocale: 'tr-TR',
        features: SystemFeatures(
          multiLanguage: true,
          rbac: true,
          auditLog: true,
          versioning: true,
          caching: true,
        ),
      ),
      organizations: Organizations(
        main: OrganizationData(
          id: 'org_main',
          name: 'Belediye',
          type: 'municipality',
          code: 'BLD',
          isActive: true,
          settings: OrganizationSettings(
            maxCoursesPerInstructor: 10,
            maxStudentsPerCourse: 30,
            defaultSessionDuration: 90,
            allowWaitlist: true,
          ),
        ),
      ),
      departments: _migrateDepartments(v1Data),
      academic: _migrateAcademic(v1Data),
      curriculum: _migrateCurriculum(v1Data),
      facilities: Facilities(classrooms: []),
      roles: _getDefaultRoles(),
      permissions: _getDefaultPermissions(),
      ui: _migrateUI(v1Data),
      localization: _getDefaultLocalization(),
      settings: _getDefaultSettings(),
      audit: _getDefaultAuditConfig(),
    );
  }

  static Departments _migrateDepartments(AppDataModel v1Data) {
    final hierarchy = <DepartmentHierarchy>[];
    final units = <Unit>[];

    int deptIndex = 0;
    for (final entry in v1Data.appConstants.birimVerileri.entries) {
      final deptId = 'dept_${deptIndex++}';
      hierarchy.add(DepartmentHierarchy(
        id: deptId,
        code: _generateCode(entry.key),
        name: entry.key,
        parentId: null,
        level: 1,
        isActive: true,
        metadata: DepartmentMetadata(
          icon: 'business',
          color: '#2196F3',
          description: '${entry.key} departmanı',
        ),
      ));

      int unitIndex = 0;
      for (final unitName in entry.value) {
        final unitId = 'unit_${deptId}_${unitIndex++}';
        units.add(Unit(
          id: unitId,
          code: _generateCode(unitName),
          name: unitName,
          departmentId: deptId,
          type: 'unit',
          address: Address(
            street: '',
            city: 'İstanbul',
            district: 'Esenler',
            postalCode: '34010',
          ),
          contact: Contact(
            phone: '+90212XXXXXXX',
            email: '${unitId}@esenler.bel.tr',
          ),
          capacity: 100,
          isActive: true,
          facilities: [],
        ));
      }
    }

    return Departments(hierarchy: hierarchy, units: units);
  }

  static Academic _migrateAcademic(AppDataModel v1Data) {
    final seasons = <Season>[];
    int seasonIndex = 0;

    for (final seasonName in v1Data.appConstants.donemler) {
      final seasonId = 'season_${seasonIndex++}';
      seasons.add(Season(
        id: seasonId,
        code: _generateCode(seasonName),
        name: seasonName,
        type: 'general',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 365)),
        isActive: true,
        registrationPeriod: RegistrationPeriod(
          start: DateTime.now().subtract(const Duration(days: 30)),
          end: DateTime.now().add(const Duration(days: 30)),
        ),
      ));
    }

    return Academic(seasons: seasons);
  }

  static Curriculum _migrateCurriculum(AppDataModel v1Data) {
    final categories = <Category>[];
    int catIndex = 0;

    for (final bransEntry in v1Data.appConstants.bransVerileri.entries) {
      final catId = 'cat_${catIndex++}';
      final subcategories = <Subcategory>[];

      int subIndex = 0;
      for (final alanEntry in bransEntry.value.entries) {
        final subId = 'sub_${catId}_${subIndex++}';
        final courses = <Course>[];

        int courseIndex = 0;
        for (final dersName in alanEntry.value) {
          final courseId = 'crs_${subId}_${courseIndex++}';
          courses.add(Course(
            id: courseId,
            code: _generateCode(dersName),
            name: dersName,
            nameEn: dersName,
            level: 'beginner',
            duration: 40,
            sessionCount: 20,
            maxStudents: 20,
            prerequisites: [],
            isActive: true,
          ));
        }

        subcategories.add(Subcategory(
          id: subId,
          code: _generateCode(alanEntry.key),
          name: alanEntry.key,
          nameEn: alanEntry.key,
          order: subIndex,
          isActive: true,
          courses: courses,
        ));
      }

      categories.add(Category(
        id: catId,
        code: _generateCode(bransEntry.key),
        name: bransEntry.key,
        nameEn: bransEntry.key,
        order: catIndex,
        isActive: true,
        metadata: CategoryMetadata(
          icon: 'category',
          color: '#2196F3',
          description: '${bransEntry.key} kategorisi',
        ),
        subcategories: subcategories,
      ));
    }

    return Curriculum(categories: categories);
  }

  static UIConfig _migrateUI(AppDataModel v1Data) {
    final mainNav = <NavigationItem>[];
    final menuSections = <MenuSection>[];

    int navIndex = 0;
    for (final section in v1Data.menuConfig.sections) {
      final sectionId = 'sec_${navIndex++}';
      final menuItems = <MenuItem>[];

      int itemIndex = 0;
      for (final item in section.items) {
        final itemId = 'menu_${sectionId}_${itemIndex++}';
        menuItems.add(MenuItem(
          id: itemId,
          title: item.title,
          titleTr: item.title,
          type: item.type ?? 'item',
          icon: 'folder',
          route: '/${item.id}',
          order: itemIndex,
          children: null,
        ));
      }

      menuSections.add(MenuSection(
        id: sectionId,
        label: section.label ?? '',
        labelTr: section.label ?? '',
        order: navIndex,
        items: menuItems,
      ));
    }

    return UIConfig(
      navigation: UINavigation(main: mainNav),
      menu: UIMenu(sections: menuSections),
    );
  }

  static Roles _getDefaultRoles() {
    return Roles(
      definitions: [
        RoleDefinition(
          id: 'role_admin',
          name: 'Administrator',
          nameTr: 'Yönetici',
          level: 100,
          permissions: ['*'],
          description: 'Full system access',
        ),
        RoleDefinition(
          id: 'role_manager',
          name: 'Manager',
          nameTr: 'Müdür',
          level: 80,
          permissions: [
            'courses.read',
            'courses.write',
            'courses.delete',
            'students.read',
            'students.write',
            'instructors.read',
            'instructors.write',
            'reports.read',
          ],
          description: 'Department management access',
        ),
        RoleDefinition(
          id: 'role_instructor',
          name: 'Instructor',
          nameTr: 'Eğitmen',
          level: 50,
          permissions: [
            'courses.read',
            'students.read',
            'attendance.write',
            'grades.write',
          ],
          description: 'Instructor access',
        ),
        RoleDefinition(
          id: 'role_student',
          name: 'Student',
          nameTr: 'Kursiyer',
          level: 10,
          permissions: [
            'my_courses.read',
            'my_attendance.read',
            'my_grades.read',
          ],
          description: 'Student access',
        ),
      ],
    );
  }

  static Permissions _getDefaultPermissions() {
    return Permissions(
      resources: [
        PermissionResource(
          id: 'res_courses',
          name: 'Courses',
          actions: ['read', 'write', 'delete'],
        ),
        PermissionResource(
          id: 'res_students',
          name: 'Students',
          actions: ['read', 'write', 'delete'],
        ),
        PermissionResource(
          id: 'res_instructors',
          name: 'Instructors',
          actions: ['read', 'write', 'delete'],
        ),
        PermissionResource(
          id: 'res_attendance',
          name: 'Attendance',
          actions: ['read', 'write'],
        ),
        PermissionResource(
          id: 'res_grades',
          name: 'Grades',
          actions: ['read', 'write'],
        ),
        PermissionResource(
          id: 'res_reports',
          name: 'Reports',
          actions: ['read'],
        ),
      ],
    );
  }

  static Localization _getDefaultLocalization() {
    return Localization(
      locales: {
        'tr': LocaleData(
          common: {
            'save': 'Kaydet',
            'cancel': 'İptal',
            'delete': 'Sil',
            'edit': 'Düzenle',
            'add': 'Ekle',
            'search': 'Ara',
            'filter': 'Filtrele',
            'export': 'Dışa Aktar',
            'import': 'İçe Aktar',
            'loading': 'Yükleniyor...',
            'error': 'Hata',
            'success': 'Başarılı',
            'warning': 'Uyarı',
            'info': 'Bilgi',
          },
          validation: {
            'required': 'Bu alan zorunludur',
            'email': 'Geçerli bir e-posta adresi giriniz',
            'phone': 'Geçerli bir telefon numarası giriniz',
            'minLength': 'En az {min} karakter giriniz',
            'maxLength': 'En fazla {max} karakter giriniz',
            'numeric': 'Sadece sayısal değer giriniz',
          },
        ),
        'en': LocaleData(
          common: {
            'save': 'Save',
            'cancel': 'Cancel',
            'delete': 'Delete',
            'edit': 'Edit',
            'add': 'Add',
            'search': 'Search',
            'filter': 'Filter',
            'export': 'Export',
            'import': 'Import',
            'loading': 'Loading...',
            'error': 'Error',
            'success': 'Success',
            'warning': 'Warning',
            'info': 'Info',
          },
          validation: {
            'required': 'This field is required',
            'email': 'Please enter a valid email address',
            'phone': 'Please enter a valid phone number',
            'minLength': 'Please enter at least {min} characters',
            'maxLength': 'Please enter at most {max} characters',
            'numeric': 'Please enter only numeric values',
          },
        ),
      },
    );
  }

  static Settings _getDefaultSettings() {
    return Settings(
      course: CourseSettings(
        defaultSessionDuration: 90,
        maxSessionDuration: 180,
        minSessionDuration: 30,
        defaultCapacity: 20,
        maxCapacity: 50,
        minCapacity: 5,
        allowWaitlist: true,
        waitlistCapacity: 10,
        minAgeDefault: 7,
        maxAgeDefault: 99,
        requireParentalConsent: true,
        parentalConsentAge: 18,
      ),
      registration: RegistrationSettings(
        openRegistrationDaysBefore: 30,
        closeRegistrationDaysAfter: 7,
        allowLateRegistration: true,
        lateRegistrationFee: 50,
        refundPolicy: RefundPolicy(
          fullRefundDaysBefore: 7,
          partialRefundDaysBefore: 3,
          partialRefundPercentage: 50,
          noRefundAfter: 0,
        ),
      ),
      attendance: AttendanceSettings(
        requireAttendance: true,
        minAttendancePercentage: 70,
        allowExcusedAbsence: true,
        maxExcusedAbsences: 3,
      ),
      grading: GradingSettings(
        scale: 'percentage',
        passingGrade: 60,
        maxGrade: 100,
        minGrade: 0,
        allowGradeAppeal: true,
        gradeAppealDays: 7,
      ),
    );
  }

  static AuditConfig _getDefaultAuditConfig() {
    return AuditConfig(
      enabled: true,
      logLevel: 'info',
      retentionDays: 365,
      events: [
        'course.created',
        'course.updated',
        'course.deleted',
        'student.enrolled',
        'student.unenrolled',
        'attendance.recorded',
        'grade.assigned',
        'user.login',
        'user.logout',
        'permission.granted',
        'permission.revoked',
      ],
    );
  }

  static String _generateCode(String text) {
    return text
        .toLowerCase()
        .replaceAll(' ', '_')
        .replaceAll('ğ', 'g')
        .replaceAll('ş', 's')
        .replaceAll('ı', 'i')
        .replaceAll('ö', 'o')
        .replaceAll('ü', 'u')
        .replaceAll('ç', 'c')
        .replaceAll('-', '_')
        .replaceAll('(', '')
        .replaceAll(')', '')
        .replaceAll('/', '_')
        .substring(0, 10);
  }
}
