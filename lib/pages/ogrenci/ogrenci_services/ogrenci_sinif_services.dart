import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:yoklama_uygulamasi/locator/locator.dart';
import 'package:yoklama_uygulamasi/model/kayitli_ogrenci.dart';
import 'package:yoklama_uygulamasi/model/sinif.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart';

class OgrenciSinifServices {
  UserProvider userProvider = locator<UserProvider>();
  final FirebaseFirestore _firebaseStore = FirebaseFirestore.instance;

  Future<Sinif?> joinSinif(String sifre) async {
    try {
      final docRef = _firebaseStore.collection("siniflar").doc(sifre);

      return await _firebaseStore.runTransaction((transaction) async {
        // 1️⃣ Oku (read)
        final snapshot = await transaction.get(docRef);

        if (!snapshot.exists) {
          throw Exception("Böyle bir sınıf yok");
        }

        // 2️⃣ Öğrenci ekle
        final ogrenciRef = docRef
            .collection("ogrenciler")
            .doc(userProvider.userModel!.id!);

        final ogrenci = KayitliOgrenci(
          ogrenciNo: "ogrenciNo",
          id: userProvider.userModel!.id!,
          isim: "isim",
          imzaAttigiHaftaIdleri: [],
        ).toMap();

        transaction.set(ogrenciRef, ogrenci);

        // 3️⃣ topOgrenciSayisi +1
        transaction.update(docRef, {
          "kayitliOgrenciIdleri": FieldValue.arrayUnion([
            userProvider.userModel!.id!,
          ]),
        });

        // 4️⃣ İlk snapshot'tan döndür
        final updatedData = snapshot.data()!;
        updatedData['topOgrenciSayisi'] =
            (updatedData['topOgrenciSayisi'] ?? 0) + 1;

        return Sinif.fromMap(updatedData);
      });
    } on Exception catch (e) {
      debugPrint("⚠️ joinSinif hatası: $e");
      return null;
    }
  }

  Future<List<Sinif>> getAllSinif() async {
    try {
      QuerySnapshot<Map<String, dynamic>> q = await _firebaseStore
          .collection("siniflar")
          .where(
            "kayitliOgrenciIdleri",
            arrayContains: userProvider.userModel!.id!,
          )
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
