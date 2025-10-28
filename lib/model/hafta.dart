class Hafta {
  final int id;
  String? anlikSifre;
  List<String> imzaAtanOgrenciIdleri;
  bool? aktifmi;
  int? sayac;
  Hafta({
    this.aktifmi,
    required this.id,
    required this.anlikSifre,
    required this.imzaAtanOgrenciIdleri,
    required this.sayac,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "anlikSifre": anlikSifre,
      "imzaAtanOgrenciIdleri": imzaAtanOgrenciIdleri,
      "aktifmi": aktifmi,
      "sayac": sayac,
    };
  }

  factory Hafta.fromMap(Map<String, dynamic> map) {
    return Hafta(
      id: map["id"],
      anlikSifre: map["anlikSifre"],
      imzaAtanOgrenciIdleri: List<String>.from(
        map["imzaAtanOgrenciIdleri"] ?? [],
      ),
      aktifmi: map["aktifmi"],
      sayac: map["sayac"],
    );
  }
}
