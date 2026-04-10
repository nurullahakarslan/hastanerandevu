class AppointmentData {
  // Step 1
  String? ad;
  String? soyad;
  String? tc;
  String? email;
  String? telefon;
  DateTime? dogumTarihi;
  String? cinsiyet;
  String? adres;

  // Step 2
  String? sigortaTuru;
  String? sigortaFirma;
  bool alerjiVarMi;
  String? alerjiAciklama;
  List<String> kronikHastaliklar;
  List<String> ilaclar;

  // Step 3
  String? sehir;
  String? hastane;
  String? bolum;
  String? doktor;

  // Step 4
  DateTime? randevuTarihi;
  String? randevuSaati;
  bool acilRandevu;
  String? notlar;

  // Step 5
  List<String> ekTetkikler;
  int refakatciSayisi;
  String? ulasimYardimi;
  bool kvkkOnay;
  bool acikRizaOnay;

  AppointmentData({
    this.ad,
    this.soyad,
    this.tc,
    this.email,
    this.telefon,
    this.dogumTarihi,
    this.cinsiyet,
    this.adres,
    this.sigortaTuru,
    this.sigortaFirma,
    this.alerjiVarMi = false,
    this.alerjiAciklama,
    this.kronikHastaliklar = const [],
    this.ilaclar = const [],
    this.sehir,
    this.hastane,
    this.bolum,
    this.doktor,
    this.randevuTarihi,
    this.randevuSaati,
    this.acilRandevu = false,
    this.notlar,
    this.ekTetkikler = const [],
    this.refakatciSayisi = 0,
    this.ulasimYardimi,
    this.kvkkOnay = false,
    this.acikRizaOnay = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'ad': ad,
      'soyad': soyad,
      'tc': tc,
      'email': email,
      'telefon': telefon,
      'dogumTarihi': dogumTarihi?.toIso8601String(),
      'cinsiyet': cinsiyet,
      'adres': adres,
      'sigortaTuru': sigortaTuru,
      'sigortaFirma': sigortaFirma,
      'alerjiVarMi': alerjiVarMi,
      'alerjiAciklama': alerjiAciklama,
      'kronikHastaliklar': kronikHastaliklar,
      'ilaclar': ilaclar,
      'sehir': sehir,
      'hastane': hastane,
      'bolum': bolum,
      'doktor': doktor,
      'randevuTarihi': randevuTarihi?.toIso8601String(),
      'randevuSaati': randevuSaati,
      'acilRandevu': acilRandevu,
      'notlar': notlar,
      'ekTetkikler': ekTetkikler,
      'refakatciSayisi': refakatciSayisi,
      'ulasimYardimi': ulasimYardimi,
      'kvkkOnay': kvkkOnay,
      'acikRizaOnay': acikRizaOnay,
    };
  }

  factory AppointmentData.fromJson(Map<String, dynamic> json) {
    return AppointmentData(
      ad: json['ad'],
      soyad: json['soyad'],
      tc: json['tc'],
      email: json['email'],
      telefon: json['telefon'],
      dogumTarihi: json['dogumTarihi'] != null ? DateTime.parse(json['dogumTarihi']) : null,
      cinsiyet: json['cinsiyet'],
      adres: json['adres'],
      sigortaTuru: json['sigortaTuru'],
      sigortaFirma: json['sigortaFirma'],
      alerjiVarMi: json['alerjiVarMi'] ?? false,
      alerjiAciklama: json['alerjiAciklama'],
      kronikHastaliklar: List<String>.from(json['kronikHastaliklar'] ?? []),
      ilaclar: List<String>.from(json['ilaclar'] ?? []),
      sehir: json['sehir'],
      hastane: json['hastane'],
      bolum: json['bolum'],
      doktor: json['doktor'],
      randevuTarihi: json['randevuTarihi'] != null ? DateTime.parse(json['randevuTarihi']) : null,
      randevuSaati: json['randevuSaati'],
      acilRandevu: json['acilRandevu'] ?? false,
      notlar: json['notlar'],
      ekTetkikler: List<String>.from(json['ekTetkikler'] ?? []),
      refakatciSayisi: json['refakatciSayisi'] ?? 0,
      ulasimYardimi: json['ulasimYardimi'],
      kvkkOnay: json['kvkkOnay'] ?? false,
      acikRizaOnay: json['acikRizaOnay'] ?? false,
    );
  }
}
