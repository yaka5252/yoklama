import 'package:flutter/material.dart';
import 'package:yoklama_uygulamasi/locator/locator.dart';
import 'package:yoklama_uygulamasi/model/hafta.dart';
import 'package:yoklama_uygulamasi/model/kayitli_ogrenci.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_services/ogretmen_hafta_service.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_services/ogretmen_ogrenci_services.dart';

enum ViewState { Busy, Idle }

class HaftaProvider extends ChangeNotifier {
  OgretmenHaftaService ogretmenHaftaService = locator<OgretmenHaftaService>();
  OgretmenOgrenciServices ogretmenOgrenciServices =
      locator<OgretmenOgrenciServices>();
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

  Future<void> yoklamayiBaslat(
    String sinifId,
    String haftaId,
    String sifre,
    int sayac,
  ) async {
    state = ViewState.Busy;
    try {
      await ogretmenHaftaService.yoklamayiBaslat(
        sinifId,
        haftaId,
        sifre,
        sayac,
      );
    } catch (e) {
      debugPrint("Yoklama baslatma hatasi: $e");
    } finally {
      state = ViewState.Idle;
    }
  }

  Future<void> yoklamayiDurdur(String sinifId, String haftaId) async {
    state = ViewState.Busy;
    try {
      await ogretmenHaftaService.yoklamayiDurdur(sinifId, haftaId);
    } catch (e) {
      debugPrint("Yoklama baslatma hatasi: $e");
    } finally {
      state = ViewState.Idle;
    }
  }

  Stream<Hafta> streamHafta(String sinifId, String haftaId) {
    debugPrint("streamHafta $sinifId $haftaId");
    return ogretmenHaftaService.streamHafta(sinifId, haftaId);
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

  Future<List<KayitliOgrenci>> getOgrenciler(
    String sinifId,
    List<String> ogrenciIdList,
  ) async {
    //   state = ViewState.Busy;
    try {
      var data = await ogretmenOgrenciServices.getOgrenciler(
        sinifId,
        ogrenciIdList,
      );

      return data;
    } catch (e) {
      return [];
    } finally {
      //  state = ViewState.Idle;
    }
  }
}
