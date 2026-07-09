import 'package:flutter/material.dart';

import 'package:kurs_yonetim_sistemi/core/menu/menu_config.dart';

import 'package:kurs_yonetim_sistemi/core/menu/menu_item.dart';

import 'package:kurs_yonetim_sistemi/features/course_management/models/course_model.dart';



class ModuleDetailPanel extends StatelessWidget {

  final String activeTitle;

  final List<CourseModel> filteredCourses;

  final CourseModel? selectedCourse;

  final VoidCallback onCloseCourse;



  const ModuleDetailPanel({

    super.key,

    required this.activeTitle,

    required this.filteredCourses,

    this.selectedCourse,

    required this.onCloseCourse,

  });



  @override

  Widget build(BuildContext context) {

    return Container(

      width: 360,

      decoration: const BoxDecoration(

        color: Colors.white,

        border: Border(left: BorderSide(color: Color(0xFFE2E8F0))),

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          _buildHeader(),

          Expanded(

            child: SingleChildScrollView(

              padding: const EdgeInsets.all(20),

              child: selectedCourse != null

                  ? _CourseDetailContent(

                      course: selectedCourse!,

                      onClose: onCloseCourse,

                    )

                  : _ModuleDetailContent(

                      activeTitle: activeTitle,

                      courseCount: filteredCourses.length,

                    ),

            ),

          ),

        ],

      ),

    );

  }



  Widget _buildHeader() {

    return Container(

      height: 70,

      padding: const EdgeInsets.symmetric(horizontal: 20),

      decoration: const BoxDecoration(

        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),

      ),

      child: Row(

        children: [

          Icon(

            selectedCourse != null ? Icons.school : Icons.info_outline,

            color: const Color(0xFF1E293B),

            size: 20,

          ),

          const SizedBox(width: 10),

          Expanded(

            child: Text(

              selectedCourse != null ? 'Kurs Detayı' : 'Modül Detayı',

              style: const TextStyle(

                fontSize: 16,

                fontWeight: FontWeight.bold,

                color: Color(0xFF1E293B),

              ),

            ),

          ),

          if (selectedCourse != null)

            IconButton(

              tooltip: 'Modül detayına dön',

              onPressed: onCloseCourse,

              icon: const Icon(Icons.close, size: 20),

            ),

        ],

      ),

    );

  }

}



class _ModuleDetailContent extends StatefulWidget {

  final String activeTitle;

  final int courseCount;



  const _ModuleDetailContent({

    required this.activeTitle,

    required this.courseCount,

  });



  @override

  State<_ModuleDetailContent> createState() => _ModuleDetailContentState();

}



class _ModuleDetailContentState extends State<_ModuleDetailContent> {

  MenuItem? menuItem;

  List<String> relatedItems = [];

  String relatedItemsTitle = 'İlişkili Tanımlar';

  bool isLoading = true;



  @override

  void initState() {

    super.initState();

    _loadData();

  }



  Future<void> _loadData() async {

    final loadedMenuItem = await MenuConfig.findByTitle(widget.activeTitle);

    final loadedRelatedItems = await _relatedItems(widget.activeTitle);

    final loadedTitle = await _relatedItemsTitle(widget.activeTitle);

    

    if (mounted) {

      setState(() {

        menuItem = loadedMenuItem;

        relatedItems = loadedRelatedItems;

        relatedItemsTitle = loadedTitle;

        isLoading = false;

      });

    }

  }



  @override

  Widget build(BuildContext context) {

    if (isLoading) {

      return const Center(child: CircularProgressIndicator());

    }



    final icon = menuItem?.icon ?? Icons.folder_open;

    final description = menuItem?.description.isNotEmpty == true

        ? menuItem!.description

        : 'Seçili modül hakkında özet bilgiler.';



    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Container(

          width: double.infinity,

          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(

            color: const Color(0xFF0F172A),

            borderRadius: BorderRadius.circular(12),

          ),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Icon(icon, color: Colors.blue, size: 32),

              const SizedBox(height: 12),

              Text(

                widget.activeTitle,

                style: const TextStyle(

                  color: Colors.white,

                  fontSize: 18,

                  fontWeight: FontWeight.bold,

                ),

              ),

              const SizedBox(height: 8),

              Text(

                description,

                style: const TextStyle(color: Colors.white70, fontSize: 13),

              ),

            ],

          ),

        ),

        const SizedBox(height: 20),

        _DetailRow(label: 'Modül Adı', value: widget.activeTitle),

        _DetailRow(label: 'Bağlı Kurs Sayısı', value: '${widget.courseCount}'),

        _DetailRow(

          label: 'Durum',

          value: widget.courseCount > 0 ? 'Aktif kayıt var' : 'Kayıt yok',

        ),

        const SizedBox(height: 24),

        const Text(

          'Modül Bilgisi',

          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),

        ),

        const SizedBox(height: 8),

        Text(

          _moduleHint(widget.activeTitle),

          style: const TextStyle(color: Color(0xFF64748B), height: 1.5),

        ),

        if (relatedItems.isNotEmpty) ...[

          const SizedBox(height: 24),

          Text(

            relatedItemsTitle,

            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),

          ),

          const SizedBox(height: 8),

          ...relatedItems.map(

            (item) => Padding(

              padding: const EdgeInsets.only(bottom: 6),

              child: Row(

                children: [

                  const Icon(Icons.circle, size: 6, color: Colors.blue),

                  const SizedBox(width: 8),

                  Expanded(

                    child: Text(item, style: const TextStyle(fontSize: 13)),

                  ),

                ],

              ),

            ),

          ),

        ],

      ],

    );

  }



  String _moduleHint(String title) {

    if (title == 'Kurs Tanımlama (Yeni)') {

      return 'Sol taraftaki formu doldurarak yeni kurs ekleyebilirsiniz. '

          'Kayıt sonrası liste otomatik güncellenir.';

    }

    if (title == 'Kur Filtrelemesi') {

      return 'Tüm kurs kayıtları listelenir. Bir satıra tıklayarak '

          'kurs detaylarını bu panelde görebilirsiniz.';

    }

    return 'Ortadaki listeden bir kurs seçerek detaylarını görüntüleyebilirsiniz. '

        'Bu modüle bağlı kayıtlar filtrelenmiş olarak gösterilir.';

  }



  Future<String> _relatedItemsTitle(String title) async {

    final birimler = await MenuConfig.getBirimler();

    final altBirimler = await MenuConfig.getAltBirimler();

    final branslar = await MenuConfig.getBranslar();

    final alanlar = await MenuConfig.getAlanlar();

    final dersler = await MenuConfig.getDersler();



    if (birimler.contains(title)) return 'Alt Birimler';

    if (altBirimler.contains(title)) return 'Bağlı Birim';

    if (branslar.contains(title)) return 'Alanlar';

    if (alanlar.contains(title)) return 'Dersler';

    if (dersler.contains(title)) return 'Bağlı Alanlar';

    return 'İlişkili Tanımlar';

  }



  Future<List<String>> _relatedItems(String title) async {

    final birimler = await MenuConfig.getBirimler();

    final altBirimler = await MenuConfig.getAltBirimler();

    final branslar = await MenuConfig.getBranslar();

    final alanlar = await MenuConfig.getAlanlar();

    final dersler = await MenuConfig.getDersler();



    if (birimler.contains(title)) {

      return MenuConfig.altBirimlerForBirim(title);

    }

    if (altBirimler.contains(title)) {

      final parent = await MenuConfig.parentBirimForAltBirim(title);

      return parent != null ? [parent] : [];

    }

    if (branslar.contains(title)) {

      return MenuConfig.alanlarForBrans(title);

    }

    if (alanlar.contains(title)) {

      final allDersler = <String>{};

      for (final brans in branslar) {

        final derslerForBrans = await MenuConfig.derslerForAlan(brans, title);

        allDersler.addAll(derslerForBrans);

      }

      return allDersler.toList();

    }

    if (dersler.contains(title)) {

      return MenuConfig.parentAlanlarForDers(title);

    }

    return [];

  }

}



class _CourseDetailContent extends StatelessWidget {

  final CourseModel course;

  final VoidCallback onClose;



  const _CourseDetailContent({

    required this.course,

    required this.onClose,

  });



  @override

  Widget build(BuildContext context) {

    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Container(

          width: double.infinity,

          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(

            gradient: LinearGradient(

              colors: [Colors.blue.shade700, Colors.blue.shade500],

            ),

            borderRadius: BorderRadius.circular(12),

          ),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Text(

                course.ders,

                style: const TextStyle(

                  color: Colors.white,

                  fontSize: 22,

                  fontWeight: FontWeight.bold,

                ),

              ),

              const SizedBox(height: 4),

              Text(

                course.derslik,

                style: const TextStyle(color: Colors.white70),

              ),

            ],

          ),

        ),

        const SizedBox(height: 20),

        _DetailRow(label: 'Birim', value: course.birim),

        _DetailRow(label: 'Alt Birim', value: course.altBirim),

        _DetailRow(label: 'Dönem', value: course.donem),

        _DetailRow(label: 'Branş', value: course.brans),

        _DetailRow(label: 'Alan', value: course.alan),

        _DetailRow(label: 'Eğitmen', value: course.egitmen),

        _DetailRow(label: 'Cinsiyet', value: course.cinsiyet),

        _DetailRow(

          label: 'Şartlar',

          value: course.sartlar != null ? '${course.sartlar!.minYas}-${course.sartlar!.maxYas} yaş, ${course.sartlar!.kontenjan} kontenjan' : '-',

        ),

        const SizedBox(height: 16),

        OutlinedButton.icon(

          onPressed: onClose,

          icon: const Icon(Icons.arrow_back, size: 16),

          label: const Text('Modül detayına dön'),

        ),

      ],

    );

  }

}



class _DetailRow extends StatelessWidget {

  final String label;

  final String value;



  const _DetailRow({required this.label, required this.value});



  @override

  Widget build(BuildContext context) {

    return Padding(

      padding: const EdgeInsets.only(bottom: 12),

      child: Row(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          SizedBox(

            width: 110,

            child: Text(

              label,

              style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),

            ),

          ),

          Expanded(

            child: Text(

              value,

              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),

            ),

          ),

        ],

      ),

    );

  }

}

