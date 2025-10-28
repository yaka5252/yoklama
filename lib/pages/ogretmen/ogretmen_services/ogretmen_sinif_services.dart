import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:yoklama_uygulamasi/locator/locator.dart';
import 'package:yoklama_uygulamasi/model/hafta.dart';
import 'package:yoklama_uygulamasi/model/sinif.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart';

class OgretmenSinifServices {
  UserProvider userProvider = locator<UserProvider>();
  final FirebaseFirestore _firebaseStore = FirebaseFirestore.instance;

  Future<Sinif?> creatSinif(Sinif sinif) async {
    try {
      // 1️⃣ Yeni sınıf ID oluştur
      final sinifRef = _firebaseStore.collection("siniflar").doc();
      sinif.id = sinifRef.id;

      // 2️⃣ Sınıf belgesini kaydet
      await sinifRef.set(sinif.toMap());

      // 3️⃣ Alt koleksiyon olarak 14 hafta ekle
      final haftalarRef = sinifRef.collection("haftalar");

      for (int i = 1; i <= 14; i++) {
        final hafta = Hafta(
          sayac: null,
          id: i,
          anlikSifre: null, // varsayılan boş şifre
          imzaAtanOgrenciIdleri: [],
          aktifmi: null,
        );

        // her haftayı "1", "2", "3" gibi ID ile kaydet
        await haftalarRef.doc(i.toString()).set(hafta.toMap());
      }

      return sinif;
    } catch (e) {
      print("Sınıf oluşturulurken hata: $e");
      return null;
    }
  }

  Future<List<Sinif>> getAllSinif() async {
    try {
      QuerySnapshot<Map<String, dynamic>> q = await _firebaseStore
          .collection("siniflar")
          .where("ogretmenId", isEqualTo: userProvider.userModel!.id!)
          .get();
      return q.docs.map((e) => Sinif.fromMap(e.data())).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> deleteSinif(String id) async {
    try {
      await _firebaseStore.collection("siniflar").doc(id).delete();
    } catch (e) {
      return;
    }
  }
}
