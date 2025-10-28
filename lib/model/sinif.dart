class Sinif {
  String isim;
  String id;
  String ogretmenId;
  List<String> kayitliOgrenciIdleri;

  Sinif({
    required this.isim,
    required this.id,
    required this.ogretmenId,
    required this.kayitliOgrenciIdleri,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'isim': isim,
      'id': id,
      "ogretmenId": ogretmenId,
      "kayitliOgrenciIdleri": kayitliOgrenciIdleri,
    };
  }

  factory Sinif.fromMap(Map<String, dynamic> map) {
    return Sinif(
      isim: map['isim'],
      id: map["id"],
      ogretmenId: map['ogretmenId'],
      kayitliOgrenciIdleri: List<String>.from(
        map['kayitliOgrenciIdleri'] ?? [],
      ),
    );
  }

  @override
  String toString() {
    return "Sinif(isim: $isim, id: $id, ogretmenId: $ogretmenId,    )";
  }
}
