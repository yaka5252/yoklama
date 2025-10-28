import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yoklama_uygulamasi/locator/locator.dart';
import 'package:yoklama_uygulamasi/model/hafta.dart';
import 'package:yoklama_uygulamasi/pages/ogrenci/ogrenci_view_provider/hafta_provider.dart';
import 'package:yoklama_uygulamasi/view_model/user_provider.dart';

class HaftaPage extends StatefulWidget {
  final Hafta hafta;
  final String sinifId;

  const HaftaPage({super.key, required this.hafta, required this.sinifId});

  @override
  State<HaftaPage> createState() => _HaftaPageState();
}

class _HaftaPageState extends State<HaftaPage> {
  final TextEditingController _imzaController = TextEditingController();

  @override
  void dispose() {
    _imzaController.dispose();
    super.dispose();
  }

  Future<void> _handleImzaSubmit(HaftaProvider provider) async {
    if (_imzaController.text.trim().isEmpty) {
      _showMessage('Lütfen imzanızı girin', isError: true);
      return;
    }
    var result = false;
    result = await provider.imzaAt(widget.sinifId, widget.hafta.id.toString());

    if (mounted) {
      if (result) {
        _showMessage('İmza başarıyla atıldı!', isError: false);
        _imzaController.clear();
      } else {
        _showMessage('İmza atılamadı. Lütfen tekrar deneyin.', isError: true);
      }
    }
  }

  void _showMessage(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final haftaProvider = Provider.of<HaftaProvider>(context);
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 360;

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
                child: const Icon(Icons.calendar_month, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hafta ${widget.hafta.id}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    'Yoklama Detayı',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: _HaftaPageBody(
          haftaProvider: haftaProvider,
          sinifId: widget.sinifId,
          haftaId: widget.hafta.id.toString(),
          isSmallScreen: isSmallScreen,
          imzaController: _imzaController,
          onImzaSubmit: _handleImzaSubmit,
        ),
      ),
    );
  }
}

class _HaftaPageBody extends StatefulWidget {
  final HaftaProvider haftaProvider;
  final String sinifId;
  final String haftaId;
  final bool isSmallScreen;
  final TextEditingController imzaController;
  final Future<void> Function(HaftaProvider) onImzaSubmit;

  const _HaftaPageBody({
    required this.haftaProvider,
    required this.sinifId,
    required this.haftaId,
    required this.isSmallScreen,
    required this.imzaController,
    required this.onImzaSubmit,
  });

  @override
  State<_HaftaPageBody> createState() => _HaftaPageBodyState();
}

class _HaftaPageBodyState extends State<_HaftaPageBody> {
  final UserProvider _userProvider = locator<UserProvider>();
  Hafta? _currentHafta;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _listenToStream();
  }

  void _listenToStream() {
    widget.haftaProvider
        .streamHafta(widget.sinifId, widget.haftaId)
        .listen(
          (hafta) {
            if (mounted) {
              // Sadece önemli değişiklikler olduğunda setState çağır
              final shouldUpdate =
                  _currentHafta == null ||
                  _currentHafta!.aktifmi != hafta.aktifmi ||
                  _currentHafta!.imzaAtanOgrenciIdleri.length !=
                      hafta.imzaAtanOgrenciIdleri.length;

              if (shouldUpdate) {
                setState(() {
                  _currentHafta = hafta;
                  _isLoading = false;
                });
              } else {
                // Sadece veriyi güncelle, UI'ı yeniden çizme
                _currentHafta = hafta;
                if (_isLoading) {
                  setState(() {
                    _isLoading = false;
                  });
                }
              }
            }
          },
          onError: (error) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
        ),
      );
    }

    if (_currentHafta == null) {
      return const Center(child: Text('Veri bulunamadı'));
    }

    final userId = _userProvider.userModel?.id ?? '';
    final hasUserSigned = _currentHafta!.imzaAtanOgrenciIdleri.contains(userId);

    return _HaftaPageContent(
      key: const ValueKey('hafta_page_content'),
      hafta: _currentHafta!,
      hasUserSigned: hasUserSigned,
      isSmallScreen: widget.isSmallScreen,
      haftaProvider: widget.haftaProvider,
      imzaController: widget.imzaController,
      onImzaSubmit: widget.onImzaSubmit,
    );
  }
}

class _HaftaPageContent extends StatefulWidget {
  final Hafta hafta;
  final bool hasUserSigned;
  final bool isSmallScreen;
  final HaftaProvider haftaProvider;
  final TextEditingController imzaController;
  final Future<void> Function(HaftaProvider) onImzaSubmit;

  const _HaftaPageContent({
    super.key,
    required this.hafta,
    required this.hasUserSigned,
    required this.isSmallScreen,
    required this.haftaProvider,
    required this.imzaController,
    required this.onImzaSubmit,
  });

  @override
  State<_HaftaPageContent> createState() => _HaftaPageContentState();
}

class _HaftaPageContentState extends State<_HaftaPageContent>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(widget.isSmallScreen ? 16 : 20),
      child: Column(
        children: [
          // Status Card
          _buildStatusCard(
            widget.hafta,
            widget.hasUserSigned,
            widget.isSmallScreen,
          ),

          const SizedBox(height: 20),

          // Active Attendance Section
          if (widget.hafta.aktifmi == true) ...[
            _CountdownCard(
              key: const ValueKey('countdown_card'),
              initialSeconds: widget.hafta.sayac ?? 0,
              isSmallScreen: widget.isSmallScreen,
            ),
            const SizedBox(height: 20),
            _SignatureFormWidget(
              anlikSifre: widget.hafta.anlikSifre,
              key: const ValueKey('signature_form'),
              provider: widget.haftaProvider,
              isSmallScreen: widget.isSmallScreen,
              imzaController: widget.imzaController,
              onSubmit: widget.onImzaSubmit,
            ),
          ],

          // Completed Attendance Section
          if (widget.hafta.aktifmi == false) ...[
            _buildCompletedCard(widget.hasUserSigned, widget.isSmallScreen),
          ],

          // Not Started Section
          if (widget.hafta.aktifmi == null) ...[
            _buildNotStartedCard(widget.isSmallScreen),
          ],

          const SizedBox(height: 20),
          _buildStatsCard(widget.hafta, widget.isSmallScreen),
        ],
      ),
    );
  }

  Widget _buildStatusCard(Hafta hafta, bool hasUserSigned, bool isSmallScreen) {
    MaterialColor statusColor;
    IconData statusIcon;
    String statusText;

    if (hafta.aktifmi == true) {
      statusColor = Colors.amber;
      statusIcon = Icons.pending_actions;
      statusText = 'Yoklama Devam Ediyor';
    } else if (hafta.aktifmi == false) {
      statusColor = hasUserSigned ? Colors.green : Colors.red;
      statusIcon = hasUserSigned ? Icons.check_circle : Icons.cancel;
      statusText = hasUserSigned ? 'İmza Attınız' : 'İmza Atmadınız';
    } else {
      statusColor = Colors.grey;
      statusIcon = Icons.schedule;
      statusText = 'Henüz Başlamadı';
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [statusColor.shade600, statusColor.shade800],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: statusColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              statusIcon,
              size: isSmallScreen ? 40 : 48,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            statusText,
            style: TextStyle(
              fontSize: isSmallScreen ? 20 : 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedCard(bool hasUserSigned, bool isSmallScreen) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isSmallScreen ? 20 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: hasUserSigned
              ? [Colors.green.shade600, Colors.green.shade800]
              : [Colors.red.shade600, Colors.red.shade800],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (hasUserSigned ? Colors.green : Colors.red).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            hasUserSigned ? Icons.check_circle : Icons.cancel,
            size: isSmallScreen ? 64 : 72,
            color: Colors.white,
          ),
          const SizedBox(height: 16),
          Text(
            'Bu haftanın yoklaması yapıldı',
            style: TextStyle(
              fontSize: isSmallScreen ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            hasUserSigned ? 'Siz imza attınız' : 'Siz imza atmadınız',
            style: TextStyle(
              fontSize: isSmallScreen ? 16 : 18,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNotStartedCard(bool isSmallScreen) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isSmallScreen ? 20 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.grey.shade600, Colors.grey.shade800],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.schedule,
            size: isSmallScreen ? 64 : 72,
            color: Colors.white,
          ),
          const SizedBox(height: 16),
          Text(
            'Henüz yoklama başlamadı',
            style: TextStyle(
              fontSize: isSmallScreen ? 18 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Öğretmeniniz yoklamayı başlattığında burada görünecektir',
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(Hafta hafta, bool isSmallScreen) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.analytics,
                  color: Colors.blue.shade700,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'İstatistikler',
                style: TextStyle(
                  fontSize: isSmallScreen ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  icon: Icons.people,
                  label: 'Toplam İmza',
                  value: hafta.imzaAtanOgrenciIdleri.length.toString(),
                  color: Colors.green,
                  isSmallScreen: isSmallScreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.calendar_today,
                  label: 'Hafta No',
                  value: hafta.id.toString(),
                  color: Colors.blue,
                  isSmallScreen: isSmallScreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required MaterialColor color,
    required bool isSmallScreen,
  }) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.shade200, width: 2),
      ),
      child: Column(
        children: [
          Icon(icon, color: color.shade700, size: isSmallScreen ? 28 : 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: isSmallScreen ? 20 : 24,
              fontWeight: FontWeight.bold,
              color: color.shade700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: isSmallScreen ? 11 : 12,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _CountdownCard extends StatefulWidget {
  final int initialSeconds;
  final bool isSmallScreen;

  const _CountdownCard({
    super.key,
    required this.initialSeconds,
    required this.isSmallScreen,
  });

  @override
  State<_CountdownCard> createState() => _CountdownCardState();
}

class _CountdownCardState extends State<_CountdownCard> {
  Timer? _countdownTimer;
  int _remainingSeconds = 0;
  int? _lastKnownSayac;

  @override
  void initState() {
    super.initState();
    _startCountdown(widget.initialSeconds);
  }

  @override
  void didUpdateWidget(_CountdownCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Stream'den yeni değer geldiğinde countdown'u güncelle
    if (oldWidget.initialSeconds != widget.initialSeconds) {
      _startCountdown(widget.initialSeconds);
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdown(int initialSeconds) {
    // Sadece sayac değeri değiştiyse yeniden başlat
    if (_lastKnownSayac == initialSeconds &&
        _countdownTimer != null &&
        _countdownTimer!.isActive) {
      return; // Zaten çalışıyor, tekrar başlatma
    }

    _lastKnownSayac = initialSeconds;
    _remainingSeconds = initialSeconds;
    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            timer.cancel();
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(widget.isSmallScreen ? 20 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade600, Colors.blue.shade800],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.timer,
                color: Colors.white,
                size: widget.isSmallScreen ? 28 : 32,
              ),
              const SizedBox(width: 12),
              Text(
                'Kalan Süre',
                style: TextStyle(
                  fontSize: widget.isSmallScreen ? 18 : 20,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _formatTime(_remainingSeconds),
            style: TextStyle(
              fontSize: widget.isSmallScreen ? 48 : 56,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignatureFormWidget extends StatefulWidget {
  final HaftaProvider provider;
  final bool isSmallScreen;
  final TextEditingController imzaController;
  final String? anlikSifre;
  final Future<void> Function(HaftaProvider) onSubmit;

  const _SignatureFormWidget({
    required this.anlikSifre,
    super.key,
    required this.provider,
    required this.isSmallScreen,
    required this.imzaController,
    required this.onSubmit,
  });

  @override
  State<_SignatureFormWidget> createState() => _SignatureFormWidgetState();
}

class _SignatureFormWidgetState extends State<_SignatureFormWidget>
    with AutomaticKeepAliveClientMixin {
  bool _isSubmitting = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Container(
      padding: EdgeInsets.all(widget.isSmallScreen ? 20 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.edit, color: Colors.green.shade700, size: 24),
              ),
              const SizedBox(width: 12),
              Text(
                'Lütfen İmza Atın',
                style: TextStyle(
                  fontSize: widget.isSmallScreen ? 18 : 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: widget.imzaController,
            enabled: !_isSubmitting,
            decoration: InputDecoration(
              hintText: 'İmzanızı buraya yazın...',
              prefixIcon: Icon(
                Icons.drive_file_rename_outline,
                color: Colors.green.shade600,
              ),
              filled: true,
              fillColor: Colors.green.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.green.shade200, width: 2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.green.shade600, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isSubmitting
                  ? null
                  : () async {
                      setState(() => _isSubmitting = true);
                      widget.imzaController.text.trim() == widget.anlikSifre
                          ? await widget.onSubmit(widget.provider)
                          : null;
                      if (mounted) {
                        setState(() => _isSubmitting = false);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          'İmza At',
                          style: TextStyle(
                            fontSize: widget.isSmallScreen ? 16 : 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
