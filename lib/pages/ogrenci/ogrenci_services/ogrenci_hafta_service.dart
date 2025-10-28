import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:yoklama_uygulamasi/locator/locator.dart';
import 'package:yoklama_uygulamasi/model/hafta.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart';

class OgrenciHaftaService {
  final FirebaseFirestore _firebaseStore = FirebaseFirestore.instance;
  final UserProvider userProvider = locator<UserProvider>();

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

  Future<bool> yoklamayiImzala(String sinifId, String haftaId) async {
    try {
      await _firebaseStore
          .collection("siniflar")
          .doc(sinifId)
          .collection("haftalar")
          .doc(haftaId)
          .update({
            "imzaAtanOgrenciIdleri": FieldValue.arrayUnion([
              "${userProvider.userModel!.id}",
            ]),
          });

      await _firebaseStore
          .collection("siniflar")
          .doc(sinifId)
          .collection("ogrenciler")
          .doc(userProvider.userModel!.id)
          .update({
            "imzaAttigiHaftaIdleri": FieldValue.arrayUnion([haftaId]),
          });
      return true;
    } catch (e) {
      return false;
    }
  }
}
