import 'package:flutter/material.dart';
import 'package:yoklama_uygulamasi/locator/locator.dart';
import 'package:yoklama_uygulamasi/model/sinif.dart';
import 'package:yoklama_uygulamasi/model/user_model.dart';
import 'package:yoklama_uygulamasi/pages/ogrenci/ogrenci_services/ogrenci_sinif_services.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart';

enum ViewState { Idle, Busy }

class OgrenciAnasayfaProvider extends ChangeNotifier {
  OgrenciSinifServices firestore_sinif_services =
      locator<OgrenciSinifServices>();
  ViewState durum = ViewState.Busy;
  UserModel? get userModel => locator<UserProvider>().userModel;
  List<Sinif> siniflar = [];

  set state(ViewState value) {
    durum = value;
    notifyListeners();
  }

  OgrenciAnasayfaProvider() {
    getAllSinif();
  }

  Future<List<Sinif>> getAllSinif() async {
    state = ViewState.Busy;
    try {
      debugPrint("${userModel!.id!}***");

      var data = await firestore_sinif_services.getAllSinif();
      siniflar = data;
      return data;
    } catch (e) {
      return [];
    } finally {
      state = ViewState.Idle;
    }
  }

  Future<void> joinSinif(String sinifId) async {
    state = ViewState.Busy;

    var data = await firestore_sinif_services.joinSinif(sinifId);
    if (data != null) {
      siniflar.add(data);
    }
    state = ViewState.Idle;
  }

  Future<void> deleteSinif(String id) async {
    await firestore_sinif_services.deleteSinif(id);

    siniflar.removeWhere((element) => element.id == id);
    notifyListeners();
  }
}
