class RuleSettingsModel {
  final int minYas;
  final int maxYas;
  final int kontenjan;
  final String cinsiyet;
  final String seviye;
  final String aciklama;
  final bool aktif;

  const RuleSettingsModel({
    required this.minYas,
    required this.maxYas,
    required this.kontenjan,
    required this.cinsiyet,
    required this.seviye,
    required this.aciklama,
    required this.aktif,
  });

  RuleSettingsModel copyWith({
    int? minYas,
    int? maxYas,
    int? kontenjan,
    String? cinsiyet,
    String? seviye,
    String? aciklama,
    bool? aktif,
  }) {
    return RuleSettingsModel(
      minYas: minYas ?? this.minYas,
      maxYas: maxYas ?? this.maxYas,
      kontenjan: kontenjan ?? this.kontenjan,
      cinsiyet: cinsiyet ?? this.cinsiyet,
      seviye: seviye ?? this.seviye,
      aciklama: aciklama ?? this.aciklama,
      aktif: aktif ?? this.aktif,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'minYas': minYas,
      'maxYas': maxYas,
      'kontenjan': kontenjan,
      'cinsiyet': cinsiyet,
      'seviye': seviye,
      'aciklama': aciklama,
      'aktif': aktif,
    };
  }
}
