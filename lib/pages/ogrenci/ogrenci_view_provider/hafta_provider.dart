import 'package:flutter/material.dart';
import 'package:yoklama_uygulamasi/locator/locator.dart';
import 'package:yoklama_uygulamasi/model/hafta.dart';
import 'package:yoklama_uygulamasi/pages/ogrenci/ogrenci_services/ogrenci_hafta_service.dart';

enum ViewState { Busy, Idle }

class HaftaProvider extends ChangeNotifier {
  OgrenciHaftaService ogretmenHaftaService = locator<OgrenciHaftaService>();

  ViewState durum = ViewState.Idle;
  String sinifId;
  List<Hafta> haftalar = [];

  set state(ViewState value) {
    durum = value;
    notifyListeners();
  }

  HaftaProvider(this.sinifId) {
    getAllHaftalar(sinifId);
    //TODO: O HAFTAYI GETİRECEKTİN
  }

  Stream<Hafta> streamHafta(String sinifId, String haftaId) {
    debugPrint("streamHafta $sinifId $haftaId");
    return ogretmenHaftaService.streamHafta(sinifId, haftaId).distinct((prev, next) {
      // true dönerse AYNI kabul edilir ve stream emit etmez
      // Önemli alanlar aynıysa true döndür (yani emit etme)
      return prev.aktifmi == next.aktifmi &&
          prev.imzaAtanOgrenciIdleri.length == next.imzaAtanOgrenciIdleri.length;
    });
  }

  Future<List<Hafta>> getAllHaftalar(String sinifId) async {
    state = ViewState.Busy;
    try {
      var data = await ogretmenHaftaService.getAllHaftalar(sinifId);
      haftalar = data;
      return data;
    } catch (e) {
      return [];
    } finally {
      state = ViewState.Idle;
    }
  }

  Future<bool> imzaAt(String sinifId, String haftaId) async {
    try {
      return await ogretmenHaftaService.yoklamayiImzala(sinifId, haftaId);
    } catch (e) {
      return false;
    }
  }
}
