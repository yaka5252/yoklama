import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_page/sinif_page/widget/hafta_card.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_view_provider/hafta_provider.dart';

class HaftalarPage extends StatefulWidget {
  final String sinifId;
  const HaftalarPage({super.key, required this.sinifId});

  @override
  State<HaftalarPage> createState() => _HaftalarPageState();
}

class _HaftalarPageState extends State<HaftalarPage> {
  // Örnek 14 haftalık veri - Provider ile değiştirilecek
  // final List<Hafta> haftalar = List.generate(
  //   14,
  //   (index) => Hafta(
  //     id: index + 1,
  //     anlikSifre: null,
  //     imzaAtanOgrenciIdleri: [],
  //     aktifmi: index == 0, // İlk hafta aktif
  //   ),
  // );
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    HaftaProvider haftaProvider = Provider.of<HaftaProvider>(context);
    return Container(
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
                child: const Icon(Icons.calendar_today, size: 24),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Haftalar',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '14 Haftalık Dönem',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: haftaProvider.durum == ViewState.Busy
            ? const Center(child: CircularProgressIndicator())
            : LayoutBuilder(
                builder: (context, constraints) {
                  // Responsive grid ayarları
                  final width = constraints.maxWidth;
                  final crossAxisCount = width > 600
                      ? 3
                      : (width > 400 ? 2 : 2);
                  final spacing = width > 600
                      ? 16.0
                      : (width > 400 ? 12.0 : 10.0);
                  final aspectRatio = width > 600
                      ? 1.15
                      : (width > 400 ? 1.1 : 1.05);
                  final padding = width > 600
                      ? 20.0
                      : (width > 400 ? 16.0 : 12.0);

                  return GridView.builder(
                    padding: EdgeInsets.all(padding),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                      childAspectRatio: aspectRatio,
                    ),
                    itemCount: haftaProvider.haftalar.length,
                    itemBuilder: (context, index) {
                      return HaftaCard(
                        sinifId: widget.sinifId,
                        hafta: haftaProvider.haftalar[index],
                        index: index,
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}
