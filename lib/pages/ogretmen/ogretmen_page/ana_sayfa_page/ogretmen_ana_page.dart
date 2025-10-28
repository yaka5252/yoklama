import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yoklama_uygulamasi/model/sinif.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_page/ana_sayfa_page/widget/ogretmen_ana_page_fla.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_page/ana_sayfa_page/widget/sinif_tile.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_view_provider/ogretmen_anasayfa_provider.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart'
    hide ViewState;
import 'package:yoklama_uygulamasi/widgets/loading_overlay.dart';

class OgretmenAnaPage extends StatefulWidget {
  const OgretmenAnaPage({super.key});

  @override
  State<OgretmenAnaPage> createState() => _OgretmenAnaPageState();
}

class _OgretmenAnaPageState extends State<OgretmenAnaPage> {
  final List<Sinif> siniflar = [
    Sinif(
      id: "1111",
      ogretmenId: "111",
      kayitliOgrenciIdleri: [],
      isim: "Dif.dENK",
    ),
  ];
  @override
  Widget build(BuildContext context) {
    final anasayfaProvider = Provider.of<OgretmenAnasayfaProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);

    return Container(
      height: MediaQuery.of(context).size.height - 75,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.green.shade50, Colors.green.shade100, Colors.white],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          elevation: 0,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.green.shade600,
                  Colors.green.shade700,
                  Colors.green.shade800,
                ],
              ),
            ),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.school, size: 24),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Sınıflarım',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Yoklama Sistemi',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () async {
                userProvider.signOut();
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: anasayfaProvider.durum == ViewState.Busy
            ? Center(child: LoadingOverlay(message: "Sınıflar yükleniyor"))
            : anasayfaProvider.siniflar.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.shade200,
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.class_outlined,
                        size: 80,
                        color: Colors.green.shade700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Henüz Sınıf Yok',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Sağ alttaki + butonuna basarak\nilk sınıfınızı oluşturabilirsiniz',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              )
            : Selector<OgretmenAnasayfaProvider, List<Sinif>>(
                selector: (context, provider) => provider.siniflar,
                builder: (context, siniflar, child) {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    itemCount: siniflar.length,
                    itemBuilder: (context, index) {
                      final sinif = siniflar[index];
                      return SinifTile(sinif: sinif, index: index);
                    },
                  );
                },
              ),
        floatingActionButton: OgretmenAnaPageFla(),
      ),
    );
  }
}
