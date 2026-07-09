import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kurs_yonetim_sistemi/core/models/app_data_model.dart';

import 'package:kurs_yonetim_sistemi/core/services/data_service.dart';

import 'package:kurs_yonetim_sistemi/core/theme/app_theme.dart';

import 'package:kurs_yonetim_sistemi/features/dashboard/models/rule_settings_model.dart';



class RulesFormPage extends ConsumerStatefulWidget {

  final String title;

  final String subtitle;

  final StateProvider<RuleSettingsModel?> provider;



  const RulesFormPage({

    super.key,

    required this.title,

    required this.subtitle,

    required this.provider,

  });



  @override

  ConsumerState<RulesFormPage> createState() => _RulesFormPageState();

}



class _RulesFormPageState extends ConsumerState<RulesFormPage> {

  final _formKey = GlobalKey<FormState>();

  final _minYasController = TextEditingController();

  final _maxYasController = TextEditingController();

  final _kontenjanController = TextEditingController();

  final _aciklamaController = TextEditingController();



  String _cinsiyet = 'Karma';

  String _seviye = 'Başlangıç';

  bool _aktif = true;



  @override

  void initState() {

    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting());

  }



  void _loadExisting() {

    final existing = ref.read(widget.provider);

    if (existing == null) return;

    _minYasController.text = existing.minYas.toString();

    _maxYasController.text = existing.maxYas.toString();

    _kontenjanController.text = existing.kontenjan.toString();

    _aciklamaController.text = existing.aciklama;

    setState(() {

      _cinsiyet = existing.cinsiyet;

      _seviye = existing.seviye;

      _aktif = existing.aktif;

    });

  }



  @override

  void dispose() {

    _minYasController.dispose();

    _maxYasController.dispose();

    _kontenjanController.dispose();

    _aciklamaController.dispose();

    super.dispose();

  }



  @override

  Widget build(BuildContext context) {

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



        final texts = snapshot.data!.uiTexts.rulesFormPage;



        return Card(

          child: SingleChildScrollView(

            padding: const EdgeInsets.all(24),

            child: Form(

              key: _formKey,

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Text(

                    widget.title,

                    style: const TextStyle(

                      fontSize: 20,

                      fontWeight: FontWeight.bold,

                    ),

                  ),

                  const SizedBox(height: 4),

                  Text(

                    widget.subtitle,

                    style: const TextStyle(color: AppTheme.textSecondary),

                  ),

                  const SizedBox(height: 24),

                  Row(

                    children: [

                      Expanded(

                        child: TextFormField(

                          controller: _minYasController,

                          decoration: InputDecoration(

                            labelText: texts.minYasLabel,

                          ),

                          keyboardType: TextInputType.number,

                          validator: (v) {

                            if (v == null || v.isEmpty) return texts.minYasValidation;

                            final n = int.tryParse(v);

                            if (n == null || n < 0) return texts.invalidNumber;

                            return null;

                          },

                        ),

                      ),

                      const SizedBox(width: 16),

                      Expanded(

                        child: TextFormField(

                          controller: _maxYasController,

                          decoration: InputDecoration(

                            labelText: texts.maxYasLabel,

                          ),

                          keyboardType: TextInputType.number,

                          validator: (v) {

                            if (v == null || v.isEmpty) return texts.maxYasValidation;

                            final n = int.tryParse(v);

                            if (n == null || n < 0) return texts.invalidNumber;

                            final min = int.tryParse(_minYasController.text);

                            if (min != null && n < min) {

                              return texts.maxYasLessThanMin;

                            }

                            return null;

                          },

                        ),

                      ),

                    ],

                  ),

                  const SizedBox(height: 16),

                  TextFormField(

                    controller: _kontenjanController,

                    decoration: InputDecoration(labelText: texts.kontenjanLabel),

                    keyboardType: TextInputType.number,

                    validator: (v) {

                      if (v == null || v.isEmpty) return texts.kontenjanValidation;

                      final n = int.tryParse(v);

                      if (n == null || n <= 0) return texts.invalidKontenjan;

                      return null;

                    },

                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(

                    decoration: InputDecoration(labelText: texts.cinsiyetLabel),

                    initialValue: _cinsiyet,

                    items: texts.cinsiyetOptions

                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))

                        .toList(),

                    onChanged: (v) => setState(() => _cinsiyet = v!),

                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(

                    decoration: InputDecoration(labelText: texts.seviyeLabel),

                    initialValue: _seviye,

                    items: texts.seviyeOptions

                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))

                        .toList(),

                    onChanged: (v) => setState(() => _seviye = v!),

                  ),

                  const SizedBox(height: 16),

                  TextFormField(

                    controller: _aciklamaController,

                    decoration: InputDecoration(

                      labelText: texts.aciklamaLabel,

                      alignLabelWithHint: true,

                    ),

                    maxLines: 4,

                  ),

                  const SizedBox(height: 16),

                  SwitchListTile(

                    contentPadding: EdgeInsets.zero,

                    title: Text(texts.aktifPasifLabel),

                    subtitle: Text(_aktif ? texts.aktifStatus : texts.pasifStatus),

                    value: _aktif,

                    onChanged: (v) => setState(() => _aktif = v),

                  ),

                  const SizedBox(height: 24),

                  SizedBox(

                    width: double.infinity,

                    child: FilledButton.icon(

                      onPressed: () => _save(texts),

                      icon: const Icon(Icons.save_outlined),

                      label: Text(texts.saveButton),

                      style: FilledButton.styleFrom(

                        padding: const EdgeInsets.symmetric(vertical: 16),

                      ),

                    ),

                  ),

                ],

              ),

            ),

          ),

        );

      },

    );

  }



  void _save(RulesFormPageTexts texts) {

    if (!_formKey.currentState!.validate()) return;



    final model = RuleSettingsModel(

      minYas: int.parse(_minYasController.text),

      maxYas: int.parse(_maxYasController.text),

      kontenjan: int.parse(_kontenjanController.text),

      cinsiyet: _cinsiyet,

      seviye: _seviye,

      aciklama: _aciklamaController.text.trim(),

      aktif: _aktif,

    );



    ref.read(widget.provider.notifier).state = model;



    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(

        content: Text('${widget.title}${texts.successMessage}'),

        backgroundColor: Colors.green,

      ),

    );

  }

}

