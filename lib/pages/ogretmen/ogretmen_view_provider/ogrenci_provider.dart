import 'package:flutter/material.dart';
import 'package:yoklama_uygulamasi/model/kayitli_ogrenci.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_services/ogretmen_ogrenci_services.dart';

enum ViewState { Busy, Idle }

class OgrenciProvider extends ChangeNotifier {
  ViewState durum = ViewState.Idle;
  OgretmenOgrenciServices ogretmenOgrenciServices = OgretmenOgrenciServices();
  String sinifId;
  List<KayitliOgrenci> ogrenciler = [];

  set state(ViewState value) {
    durum = value;
    notifyListeners();
  }

  OgrenciProvider(this.sinifId) {
    getAllOgrenci(sinifId);
  }

  Future<List<KayitliOgrenci>> getAllOgrenci(String sinifId) async {
    state = ViewState.Busy;
    try {
      var data = await ogretmenOgrenciServices.getAllOgrenci(sinifId);
      ogrenciler = data;
      return data;
    } catch (e) {
      return [];
    } finally {
      state = ViewState.Idle;
    }
  }
}
