import 'package:flutter/material.dart';
import 'package:yoklama_uygulamasi/locator/locator.dart';
import 'package:yoklama_uygulamasi/model/user_model.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart';

enum ViewState { Idle, Busy }

class ProfilPageProvider extends ChangeNotifier {
  ViewState deger = ViewState.Idle;

  UserProvider _userProvider = locator<UserProvider>();

  set state(ViewState value) {
    deger = value;
    notifyListeners();
  }

  Future<void> updateUser(UserModel userModel) async {
    _userProvider.updateUser(userModel);
  }
}
