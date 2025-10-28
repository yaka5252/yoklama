import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:yoklama_uygulamasi/pages/home_page/home_page.dart';
import 'package:yoklama_uygulamasi/pages/sign_in_page/sign_in_page.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart';
import 'package:yoklama_uygulamasi/widgets/loading_overlay.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  late UserProvider _userProvider;

  @override
  Widget build(BuildContext context) {
    _userProvider = Provider.of<UserProvider>(context);
    if (_userProvider.signInDeger == ViewState.Idle) {
      if (_userProvider.userModel == null) {
        return SignInPage();
      } else {
        return HomePage();
      }
    } else {
      return Scaffold(
        body: Center(child: LoadingOverlay(message: "Giriş Yapılıyor")),
      );
    }
  }
}
