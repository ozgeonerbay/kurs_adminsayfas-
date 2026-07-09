class AppConstants {
  static const List<String> solMenuBasliklari = [
    "Müdürlükler",
    "Birimler",
    "Alt Birimler",
    "Dönem",
    "Branş",
    "Alan (Alt Branşlar)",
    "Dersler",
    "Kur Filtrelemesi",
    "Kurs Tanımlama (Yeni)"
  ];

  // Derleyicinin aradığı listenin ismi ve yapısı:
  static const List<String> donemler = [
    "Cemil Meriç Kültür Sanat Sezonu",
    "2025-2026 Kadın Aile Öğretim Sezonu",
    "2025-2026 Naim Süleymanoğlu Spor Sezonu"
  ];

  static const Map<String, List<String>> birimVerileri = {
    "Kültür İşleri": ["Dr.Kadir Topbaş Kültür Sanat Merkezi", "Dede Torun Aktivite Merkezi"],
    "Gençlik ve Spor": ["15 Temmuz Gençlik Merkezi", "Mehmet Öcalan Spor Kompleksi"],
    "Kadın ve Aile": ["Esma Biltacı Anne Çocuk Kampüsü"]
  };

  static const Map<String, Map<String, List<String>>> bransVerileri = {
    "Sanat Kursları": {
      "Sahne Sanatları": ["Tiyatro", "Diksiyon","Ebru", "Seramik","Drama", "Hitabet","Gitar", "Piyano","Bağlama", "Çini boyama","Radyo Sunuculuğu", "Esenler Medya Akademisi","Serbest Yüzme", "Dalış", "Kürek Sporları", "Okuma-Yazma", "LGS Matematik", "YKS Fizik", "LGS Hazırlık", "YKS Kampı", "Dikiş Nakış", "Kendi Evinin Ustası ol"],
      "El Sanatları":["Tiyatro", "Diksiyon","Ebru", "Seramik","Drama", "Hitabet","Gitar", "Piyano","Bağlama", "Çini boyama","Radyo Sunuculuğu", "Esenler Medya Akademisi","Serbest Yüzme", "Dalış", "Kürek Sporları", "Okuma-Yazma", "LGS Matematik", "YKS Fizik", "LGS Hazırlık", "YKS Kampı", "Dikiş Nakış", "Kendi Evinin Ustası ol"],
    },
    "Spor Kursları": {
      "Takım Sporları": ["Futbol", "Basketbol"],
      "Bireysel Sporlar": ["Yüzme", "Tenis"]
    }
  };
}