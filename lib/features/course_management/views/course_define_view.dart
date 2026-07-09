import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';
import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';
import 'package:kurs_yonetim_sistemi/features/course_management/models/course_model.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/models/rule_settings_model.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/providers/entity_data_provider.dart';
import 'package:kurs_yonetim_sistemi/features/dashboard/widgets/content/rules_form_page.dart';

class CourseDefineView extends ConsumerStatefulWidget {
  final Function(CourseModel) onCourseSaved;
  const CourseDefineView({super.key, required this.onCourseSaved});

  @override
  ConsumerState<CourseDefineView> createState() => _CourseDefineViewState();
}

class _CourseDefineViewState extends ConsumerState<CourseDefineView> {
  final _formKey = GlobalKey<FormState>();

  String? _secilenBirim;
  String? _secilenAltBirim;
  String? _secilenDonem;
  String? _secilenBrans;
  String? _secilenAlan;
  String? _secilenDers;

  final _derslikController = TextEditingController();
  final _egitmenController = TextEditingController();
  String _secilenCinsiyet = "Karma";
  RuleSettingsModel? _secilenSart;
  String? _secilenKural;

  // Mühendislik Standardı: Bellek yönetimini sağlamak için controller'ları temizliyoruz
  @override
  void dispose() {
    _derslikController.dispose();
    _egitmenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sartlar = ref.watch(sartlarProvider);
    final kurallar = ref.watch(kurallarProvider);
    
    return FutureBuilder<AppDataModel>(
      future: DataService.loadAppData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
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
                const SizedBox(height: 8),
                Text(
                  snapshot.error.toString(),
                  style: const TextStyle(fontSize: 12, color: Colors.red),
                ),
              ],
            ),
          );
        }

        final data = snapshot.data!;
        final texts = data.uiTexts.courseDefineView;
        final constants = data.appConstants;

        // Dropdown item'ları oluştur
        final birimItems = constants.birimVerileri.keys
            .map((b) => DropdownMenuItem(value: b, child: Text(b)))
            .toList();
        final donemItems = constants.donemler
            .map((d) => DropdownMenuItem(value: d, child: Text(d)))
            .toList();
        final bransItems = constants.bransVerileri.keys
            .map((b) => DropdownMenuItem(value: b, child: Text(b)))
            .toList();

        final altBirimItems = _secilenBirim == null
            ? <DropdownMenuItem<String>>[]
            : constants.birimVerileri[_secilenBirim]!
                .map((ab) => DropdownMenuItem(value: ab, child: Text(ab)))
                .toList();

        final alanItems = _secilenBrans == null
            ? <DropdownMenuItem<String>>[]
            : constants.bransVerileri[_secilenBrans]!
                .keys
                .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                .toList();

        final dersItems = (_secilenBrans == null || _secilenAlan == null)
            ? <DropdownMenuItem<String>>[]
            : constants.bransVerileri[_secilenBrans]![_secilenAlan]!
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList();

        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: const BorderSide(color: Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texts.formTitle,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 20),

                  // --- BİRİM & ALT BİRİM (İlişkili) ---
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(labelText: texts.birimLabel),
                    initialValue: _secilenBirim,
                    items: birimItems,
                    onChanged: (val) => setState(() {
                      _secilenBirim = val;
                      _secilenAltBirim = null; // Birim değişince alt birimi sıfırla
                    }),
                    validator: (val) => val == null ? texts.birimValidation : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(labelText: texts.altBirimLabel),
                    initialValue: _secilenAltBirim,
                    items: altBirimItems,
                    onChanged: (val) => setState(() => _secilenAltBirim = val),
                    validator: (val) => val == null ? texts.altBirimValidation : null,
                  ),
                  const SizedBox(height: 12),

                  // --- DÖNEM ---
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(labelText: texts.donemLabel),
                    initialValue: _secilenDonem,
                    items: donemItems,
                    onChanged: (val) => setState(() => _secilenDonem = val),
                    validator: (val) => val == null ? texts.donemValidation : null,
                  ),
                  const SizedBox(height: 12),

                  // --- BRANŞ & ALAN & DERS (Üçlü İlişkili) ---
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(labelText: texts.bransLabel),
                    initialValue: _secilenBrans,
                    items: bransItems,
                    onChanged: (val) => setState(() {
                      _secilenBrans = val;
                      _secilenAlan = null;
                      _secilenDers = null;
                    }),
                    validator: (val) => val == null ? texts.bransValidation : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(labelText: texts.alanLabel),
                    initialValue: _secilenAlan,
                    items: alanItems,
                    onChanged: (val) => setState(() {
                      _secilenAlan = val;
                      _secilenDers = null;
                    }),
                    validator: (val) => val == null ? texts.alanValidation : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(labelText: texts.dersLabel),
                    initialValue: _secilenDers,
                    items: dersItems,
                    onChanged: (val) => setState(() => _secilenDers = val),
                    validator: (val) => val == null ? texts.dersValidation : null,
                  ),
                  const SizedBox(height: 12),

                  // --- TEXT ALANLARI ---
                  TextFormField(
                    controller: _derslikController,
                    decoration: InputDecoration(labelText: texts.derslikLabel),
                    validator: (val) => val!.isEmpty ? texts.derslikValidation : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _egitmenController,
                    decoration: InputDecoration(labelText: texts.egitmenLabel),
                    validator: (val) => val!.isEmpty ? texts.egitmenValidation : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<RuleSettingsModel>(
                          decoration: InputDecoration(labelText: texts.sartlarLabel),
                          initialValue: _secilenSart,
                          items: sartlar.isEmpty
                              ? [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text('Henüz şart tanımlanmadı'),
                                  ),
                                ]
                              : [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text('Şart seçiniz'),
                                  ),
                                  ...sartlar.map(
                                    (sart) => DropdownMenuItem(
                                      value: sart,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Yaş: ${sart.minYas}-${sart.maxYas}, Kontenjan: ${sart.kontenjan}',
                                            style: const TextStyle(fontWeight: FontWeight.w500),
                                          ),
                                          Text(
                                            '${sart.cinsiyet}, ${sart.seviye}',
                                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                                          ),
                                          if (sart.aciklama.isNotEmpty)
                                            Text(
                                              sart.aciklama,
                                              style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                          onChanged: (val) => setState(() => _secilenSart = val),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        tooltip: 'Yeni Şart Ekle',
                        onPressed: _showAddSartDialog,
                        color: Colors.blue,
                      ),
                    ],
                  ),
                  if (_secilenSart != null && _secilenSart!.aciklama.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _secilenSart!.aciklama,
                              style: TextStyle(color: Colors.blue.shade900, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(labelText: 'Kural'),
                          initialValue: _secilenKural,
                          items: kurallar.isEmpty
                              ? [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text('Henüz kural tanımlanmadı'),
                                  ),
                                ]
                              : [
                                  DropdownMenuItem(
                                    value: null,
                                    child: Text('Kural seçiniz'),
                                  ),
                                  ...kurallar.map(
                                    (kural) => DropdownMenuItem(
                                      value: kural,
                                      child: Text(kural),
                                    ),
                                  ),
                                ],
                          onChanged: (val) => setState(() => _secilenKural = val),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        tooltip: 'Yeni Kural Ekle',
                        onPressed: _showAddKuralDialog,
                        color: Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(labelText: texts.cinsiyetLabel),
                    initialValue: _secilenCinsiyet,
                    items: texts.cinsiyetOptions.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) => setState(() => _secilenCinsiyet = val!),
                  ),
                  const SizedBox(height: 24),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _kaydet,
                    child: Text(texts.saveButtonText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _kaydet() async {
    if (_formKey.currentState!.validate()) {
      final data = await DataService.loadAppData();
      final texts = data.uiTexts.courseDefineView;

      final yeniKurs = CourseModel(
        id: DateTime.now().millisecondsSinceEpoch,
        birim: _secilenBirim!,
        altBirim: _secilenAltBirim!,
        donem: _secilenDonem!,
        brans: _secilenBrans!,
        alan: _secilenAlan!,
        ders: _secilenDers!,
        derslik: _derslikController.text,
        cinsiyet: _secilenCinsiyet,
        egitmen: _egitmenController.text,
        sartlar: _secilenSart,
        kural: _secilenKural,
      );

      widget.onCourseSaved(yeniKurs);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(texts.successMessage),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _showAddSartDialog() {
    final tempProvider = StateProvider<RuleSettingsModel?>((ref) => null);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: 600,
          height: 700,
          child: RulesFormPage(
            title: 'Yeni Şart Ekle',
            subtitle: 'Kurs katılım şartlarını tanımlayın',
            provider: tempProvider,
          ),
        ),
      ),
    ).then((_) {
      final newSart = ref.read(tempProvider);
      if (newSart != null) {
        ref.read(sartlarProvider.notifier).addSart(newSart);
        setState(() {
          _secilenSart = newSart;
        });
      }
    });
  }

  void _showAddKuralDialog() {
    final _kuralController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yeni Kural Ekle'),
        content: TextField(
          controller: _kuralController,
          decoration: const InputDecoration(
            labelText: 'Kural Adı',
            hintText: 'Örn: Ön koşul: Temel kurs tamamlanmalı',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () {
              final kuralAdi = _kuralController.text.trim();
              if (kuralAdi.isNotEmpty) {
                ref.read(kurallarProvider.notifier).add(kuralAdi);
                setState(() {
                  _secilenKural = kuralAdi;
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }
}