import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_page/sinif_page/haftalar_page.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_page/sinif_page/ogrenciler_page.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_view_provider/hafta_provider.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_view_provider/ogrenci_provider.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/widgets/tab_item_button.dart';

class SinifPage extends StatefulWidget {
  final String sinifId;
  const SinifPage({super.key, required this.sinifId});

  @override
  State<SinifPage> createState() => _SinifPageState();
}

class _SinifPageState extends State<SinifPage> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _pages = [
      ChangeNotifierProvider(
        create: (context) => HaftaProvider(widget.sinifId),
        child: HaftalarPage(sinifId: widget.sinifId),
      ),
      ChangeNotifierProvider(
        create: (context) => OgrenciProvider(widget.sinifId),
        child: OgrencilerPage(sinifId: widget.sinifId),
      ),
    ];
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
              label: "Haftalar",
              index: 0,
              isSelected: _selectedIndex == 0,
              onTap: () => _onItemTapped(0),
            ),
            TabItemButton(
              icon: Icons.person,
              label: "Oğrenciler",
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
