import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kurs_yonetim_sistemi/core/menu/menu_config.dart';

import 'package:kurs_yonetim_sistemi/core/services/local_storage_service.dart';

import 'package:kurs_yonetim_sistemi/features/dashboard/models/rule_settings_model.dart';



class EntityListNotifier extends StateNotifier<List<String>> {

  final String storageKey;



  EntityListNotifier(super.initial, {this.storageKey = ''});



  Future<void> _loadFromStorage(String key) async {

    await LocalStorageService.init();

    List<String> storageData = [];

    switch (key) {

      case 'birimler':

        storageData = await LocalStorageService.getBirimler();

        break;

      case 'alt_birimler':

        storageData = await LocalStorageService.getAltBirimler();

        break;

      case 'donemler':

        storageData = await LocalStorageService.getDonemler();

        break;

      case 'branslar':

        storageData = await LocalStorageService.getBranslar();

        break;

      case 'alanlar':

        storageData = await LocalStorageService.getAlanlar();

        break;

      case 'dersler':

        storageData = await LocalStorageService.getDersler();

        break;

      case 'derslikler':

        storageData = await LocalStorageService.getDerslikler();

        break;

    }

    final jsonData = await MenuConfig.childrenFor(key);

    final combined = {...storageData, ...jsonData}.toList();

    state = combined;

  }



  void add(String item) async {

    if (!state.contains(item)) {

      state = [...state, item];

      if (storageKey.isNotEmpty) {

        await LocalStorageService.init();

        switch (storageKey) {

          case 'birimler':

            await LocalStorageService.addBirim(item);

            break;

          case 'alt_birimler':

            await LocalStorageService.addAltBirim(item);

            break;

          case 'donemler':

            await LocalStorageService.addDonem(item);

            break;

          case 'branslar':

            await LocalStorageService.addBrans(item);

            break;

          case 'alanlar':

            await LocalStorageService.addAlan(item);

            break;

          case 'dersler':

            await LocalStorageService.addDers(item);

            break;

          case 'derslikler':

            await LocalStorageService.addDerslik(item);

            break;

        }

      }

    }

  }



  void remove(String item) async {

    state = state.where((e) => e != item).toList();

    if (storageKey.isNotEmpty) {

      await LocalStorageService.init();

      switch (storageKey) {

        case 'birimler':

          await LocalStorageService.removeBirim(item);

          break;

        case 'alt_birimler':

          await LocalStorageService.removeAltBirim(item);

          break;

        case 'donemler':

          await LocalStorageService.removeDonem(item);

          break;

        case 'branslar':

          await LocalStorageService.removeBrans(item);

          break;

        case 'alanlar':

          await LocalStorageService.removeAlan(item);

          break;

        case 'dersler':

          await LocalStorageService.removeDers(item);

          break;

        case 'derslikler':

          await LocalStorageService.removeDerslik(item);

          break;

      }

    }

  }

}



final mudurlerProvider = StateNotifierProvider<EntityListNotifier, List<String>>(

  (ref) => EntityListNotifier([

    'Ahmet YILMAZ',

    'Fatma DEMİR',

    'Mehmet KAYA',

  ]),

);



final birimlerProvider = StateNotifierProvider<EntityListNotifier, List<String>>(

  (ref) => EntityListNotifier([], storageKey: 'birimler').._loadFromStorage('birimler'),

);



final altBirimlerProvider = StateNotifierProvider<EntityListNotifier, List<String>>(

  (ref) => EntityListNotifier([], storageKey: 'alt_birimler').._loadFromStorage('alt_birimler'),

);



final donemlerProvider = StateNotifierProvider<EntityListNotifier, List<String>>(

  (ref) => EntityListNotifier([], storageKey: 'donemler').._loadFromStorage('donemler'),

);



final branslarProvider = StateNotifierProvider<EntityListNotifier, List<String>>(

  (ref) => EntityListNotifier([], storageKey: 'branslar').._loadFromStorage('branslar'),

);



final alanlarProvider = StateNotifierProvider<EntityListNotifier, List<String>>(

  (ref) => EntityListNotifier([], storageKey: 'alanlar').._loadFromStorage('alanlar'),

);



final derslerProvider = StateNotifierProvider<EntityListNotifier, List<String>>(

  (ref) => EntityListNotifier([], storageKey: 'dersler').._loadFromStorage('dersler'),

);



final siniflarProvider = StateNotifierProvider<EntityListNotifier, List<String>>(

  (ref) => EntityListNotifier(['Atölye A', 'Atölye B', 'Salon 1', 'Spor Salonu'], storageKey: 'derslikler').._loadFromStorage('derslikler'),

);



class KurallarNotifier extends StateNotifier<List<String>> {

  final String storageKey;



  KurallarNotifier(super.initial, {this.storageKey = ''});



  Future<void> _loadFromStorage() async {

    await LocalStorageService.init();

    List<String> storageData = await LocalStorageService.getKurallar();

    state = storageData;

  }



  void add(String item) async {

    if (!state.contains(item)) {

      state = [...state, item];

      if (storageKey.isNotEmpty) {

        await LocalStorageService.init();

        await LocalStorageService.saveKurallar(state);

      }

    }

  }



  void remove(String item) async {

    state = state.where((e) => e != item).toList();

    if (storageKey.isNotEmpty) {

      await LocalStorageService.init();

      await LocalStorageService.saveKurallar(state);

    }

  }

}



final kurallarProvider = StateNotifierProvider<KurallarNotifier, List<String>>(

  (ref) => KurallarNotifier([], storageKey: 'kurallar').._loadFromStorage(),

);



class SartlarNotifier extends StateNotifier<List<RuleSettingsModel>> {

  SartlarNotifier() : super([]);



  void addSart(RuleSettingsModel sart) {

    state = [...state, sart];

  }



  void removeSart(int index) {

    state = state.asMap().entries.where((entry) => entry.key != index).map((entry) => entry.value).toList();

  }



  void updateSart(int index, RuleSettingsModel sart) {

    state = [

      for (int i = 0; i < state.length; i++)

        if (i == index) sart else state[i]

    ];

  }

}



final sartlarProvider = StateNotifierProvider<SartlarNotifier, List<RuleSettingsModel>>(

  (ref) => SartlarNotifier(),

);

