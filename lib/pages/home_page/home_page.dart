import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:yoklama_uygulamasi/pages/ogrenci/ogrenci_page/ana_sayfa_page/ogrenci_ana_page.dart';
import 'package:yoklama_uygulamasi/pages/ogrenci/ogrenci_view_provider/ogrenci_ana_sayfa_provider.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/widgets/tab_item_button.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_page/ana_sayfa_page/ogretmen_ana_page.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_view_provider/ogretmen_anasayfa_provider.dart';
import 'package:yoklama_uygulamasi/pages/profil_page/profil_page.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late UserProvider _userProvider;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _userProvider = Provider.of<UserProvider>(context, listen: false);

    if (_userProvider.userModel!.derece == "ogrenci") {
      _pages = [
        ChangeNotifierProvider(
          create: (context) => OgrenciAnasayfaProvider(),
          child: OgrenciAnaPage(),
        ),
        ProfilPage(),
      ];
    } else {
      _pages = [
        ChangeNotifierProvider(
          create: (context) => OgretmenAnasayfaProvider(),
          child: OgretmenAnaPage(),
        ),
        ProfilPage(),
      ];
    }
  }

  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  late List<Widget> _pages;
  @override
  Widget build(BuildContext context) {
    // _userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      extendBody: true,
      // backgroundColor: Colors.transparent,
      body: IndexedStack(index: _selectedIndex, children: _pages),
      //  _pages[_selectedIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(12),
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            TabItemButton(
              icon: Icons.home,
              label: "Ana Sayfa",
              index: 0,
              isSelected: _selectedIndex == 0,
              onTap: () => _onItemTapped(0),
            ),
            TabItemButton(
              icon: Icons.person,
              label: "Profil",
              index: 1,
              isSelected: _selectedIndex == 1,
              onTap: () => _onItemTapped(1),
            ),
          ],
        ),
      ),
    );
  }
}
