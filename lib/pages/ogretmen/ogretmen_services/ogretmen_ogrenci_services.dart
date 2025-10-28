import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:yoklama_uygulamasi/locator/locator.dart';
import 'package:yoklama_uygulamasi/model/kayitli_ogrenci.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart';

class OgretmenOgrenciServices {
  UserProvider userProvider = locator<UserProvider>();
  final FirebaseFirestore _firebaseStore = FirebaseFirestore.instance;

  Future<void> saveOgrenci(KayitliOgrenci ogrenci, String sinifId) async {
    try {
      await _firebaseStore
          .collection("siniflar")
          .doc(sinifId)
          .collection("ogrenciler")
          .doc(ogrenci.id)
          .set(ogrenci.toMap());
    } catch (e) {
      return;
    }
  }

  Future<List<KayitliOgrenci>> getAllOgrenci(String sinifId) async {
    try {
      QuerySnapshot<Map<String, dynamic>> q = await _firebaseStore
          .collection("siniflar")
          .doc(sinifId)
          .collection("ogrenciler")
          .get();
      return q.docs.map((e) => KayitliOgrenci.fromMap(e.data())).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<KayitliOgrenci>> getOgrenciler(
    String sinifId,
    List<String> ogrenciIdList,
  ) async {
    try {
      return await _firebaseStore
          .collection("siniflar")
          .doc(sinifId)
          .collection("ogrenciler")
          .where("id", whereIn: ogrenciIdList)
          .get()
          .then(
            (querySnapshot) => querySnapshot.docs
                .map((doc) => KayitliOgrenci.fromMap(doc.data()))
                .toList(),
          );
    } catch (e) {
      throw sinifId;
    } finally {
      debugPrint(sinifId);
    }
  }
}
