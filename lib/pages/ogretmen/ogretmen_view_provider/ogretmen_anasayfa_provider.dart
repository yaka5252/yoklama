import 'package:flutter/material.dart';
import 'package:yoklama_uygulamasi/locator/locator.dart';
import 'package:yoklama_uygulamasi/model/sinif.dart';
import 'package:yoklama_uygulamasi/model/user_model.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_services/ogretmen_sinif_services.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart';

enum ViewState { Idle, Busy }

class OgretmenAnasayfaProvider extends ChangeNotifier {
  OgretmenSinifServices firestore_sinif_services =
      locator<OgretmenSinifServices>();
  ViewState durum = ViewState.Idle;
  UserModel? get userModel => locator<UserProvider>().userModel;
  List<Sinif> siniflar = [];

  set state(ViewState value) {
    durum = value;
    notifyListeners();
  }

  OgretmenAnasayfaProvider() {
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

  Future<void> creatSinif(Sinif sinif) async {
    sinif.ogretmenId = userModel!.id!;
    var data = await firestore_sinif_services.creatSinif(sinif);
    if (data != null) {
      siniflar.add(data);
      notifyListeners();
    }
  }

  Future<void> deleteSinif(String id) async {
    await firestore_sinif_services.deleteSinif(id);

    siniflar.removeWhere((element) => element.id == id);
    notifyListeners();
  }
}
