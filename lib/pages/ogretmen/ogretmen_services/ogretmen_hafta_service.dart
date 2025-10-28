import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:yoklama_uygulamasi/model/hafta.dart';
import 'package:yoklama_uygulamasi/model/kayitli_ogrenci.dart';

class OgretmenHaftaService {
  final FirebaseFirestore _firebaseStore = FirebaseFirestore.instance;

  Future<void> yoklamayiBaslat(
    String sinifId,
    String haftaId,
    String sifre,
    int sayac,
  ) async {
    try {
      await _firebaseStore
          .collection("siniflar")
          .doc(sinifId)
          .collection("haftalar")
          .doc(haftaId)
          .update({"anlikSifre": sifre, "aktifmi": true, "sayac": sayac});
    } catch (e) {
      debugPrint("Yoklama baslatma hatasi: $e");
    }
  }

  Future<void> yoklamayiDurdur(String sinifId, String haftaId) async {
    try {
      await _firebaseStore
          .collection("siniflar")
          .doc(sinifId)
          .collection("haftalar")
          .doc(haftaId)
          .update({"anlikSifre": null, "aktifmi": false});
    } catch (e) {
      debugPrint("Yoklama baslatma hatasi: $e");
    }
  }

  Stream<Hafta> streamHafta(String sinifId, String haftaId) {
    try {
      return _firebaseStore
          .collection("siniflar")
          .doc(sinifId)
          .collection("haftalar")
          .doc(haftaId)
          .snapshots()
          .map((doc) => Hafta.fromMap(doc.data()!));
    } catch (e) {
      throw sinifId;
    } finally {
      debugPrint(sinifId);
    }
  }

  Future<List<Hafta>> getAllHaftalar(String sinifId) async {
    try {
      return await _firebaseStore
          .collection("siniflar")
          .doc(sinifId)
          .collection("haftalar")
          .get()
          .then(
            (querySnapshot) => querySnapshot.docs
                .map((doc) => Hafta.fromMap(doc.data()))
                .toList(),
          );
    } catch (e) {
      throw sinifId;
    } finally {
      debugPrint(sinifId);
    }
  }
}
