import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yoklama_uygulamasi/model/kayitli_ogrenci.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_page/sinif_page/widget/ogrenci_card.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_view_provider/ogrenci_provider.dart';

class OgrencilerPage extends StatefulWidget {
  final String sinifId;
  const OgrencilerPage({super.key, required this.sinifId});

  @override
  State<OgrencilerPage> createState() => _OgrencilerPageState();
}

class _OgrencilerPageState extends State<OgrencilerPage> {
  final TextEditingController _searchController = TextEditingController();
  late final ogrenciProvider = Provider.of<OgrenciProvider>(context);
  String _searchQuery = '';

  // Örnek öğrenci verileri - Provider ile değiştirilecek

  List<KayitliOgrenci> get filtrelenmisOgrenciler {
    if (_searchQuery.isEmpty) {
      return ogrenciProvider.ogrenciler;
    }
    return ogrenciProvider.ogrenciler.where((ogrenci) {
      return ogrenci.isim.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          ogrenci.ogrenciNo.contains(_searchQuery);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ogrenciProvider = Provider.of<OgrenciProvider>(context);
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 360;
    final padding = size.width > 600 ? 20.0 : (size.width > 400 ? 16.0 : 12.0);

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
                child: const Icon(Icons.people, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Öğrenciler',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${ogrenciProvider.ogrenciler.length} Kayıtlı Öğrenci',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: ogrenciProvider.durum == ViewState.Busy
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Arama bölümü
                  Container(
                    margin: EdgeInsets.all(padding),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.shade200,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Öğrenci ara...',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: isSmallScreen ? 14 : 16,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.green.shade600,
                          size: isSmallScreen ? 22 : 24,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.clear,
                                  color: Colors.grey.shade400,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _searchController.clear();
                                    _searchQuery = '';
                                  });
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: isSmallScreen ? 16 : 20,
                          vertical: isSmallScreen ? 14 : 16,
                        ),
                      ),
                    ),
                  ),
                  // Öğrenci listesi
                  Expanded(
                    child: filtrelenmisOgrenciler.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(32),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.search_off,
                                    size: 64,
                                    color: Colors.green.shade700,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Öğrenci Bulunamadı',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade900,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Arama kriterlerinizi değiştirin',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.symmetric(
                              horizontal: padding,
                              vertical: 8,
                            ),
                            itemCount: filtrelenmisOgrenciler.length,
                            itemBuilder: (context, index) {
                              return OgrenciCard(
                                ogrenci: filtrelenmisOgrenciler[index],
                                index: index,
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
