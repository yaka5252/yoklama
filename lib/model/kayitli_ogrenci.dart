class KayitliOgrenci {
  final String id;
  final String isim;
  final String ogrenciNo;
  final List<String> imzaAttigiHaftaIdleri;

  KayitliOgrenci({
    required this.ogrenciNo,
    required this.id,
    required this.isim,
    required this.imzaAttigiHaftaIdleri,
  });

  Map<String, dynamic> toMap() {
    return {
      "ogrenciNo": ogrenciNo,
      "id": id,
      "isim": isim,
      "imzaAttigiHaftaIdleri": imzaAttigiHaftaIdleri,
    };
  }

  factory KayitliOgrenci.fromMap(Map<String, dynamic> map) {
    return KayitliOgrenci(
      ogrenciNo: map["ogrenciNo"],
      id: map["id"],
      isim: map["isim"],
      imzaAttigiHaftaIdleri: List<String>.from(
        map["imzaAttigiHaftaIdleri"] ?? [],
      ),
    );
  }
}
