import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yoklama_uygulamasi/model/hafta.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_page/sinif_page/hafta_page.dart';
import 'package:yoklama_uygulamasi/pages/ogretmen/ogretmen_view_provider/hafta_provider.dart';

class HaftaCard extends StatefulWidget {
  const HaftaCard({
    required this.sinifId,
    required this.hafta,
    required this.index,
  });

  final Hafta hafta;
  final int index;
  final String sinifId;

  @override
  State<HaftaCard> createState() => HaftaCardState();
}

class HaftaCardState extends State<HaftaCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    HaftaProvider haftaProvider = Provider.of<HaftaProvider>(context);
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 360;
    final isMediumScreen = size.width >= 360 && size.width < 600;

    final colors = [
      [Colors.green.shade600, Colors.green.shade800],
      [Colors.teal.shade600, Colors.teal.shade800],
      [Colors.lightGreen.shade600, Colors.lightGreen.shade800],
      [Colors.cyan.shade600, Colors.cyan.shade800],
    ];

    final gradientColors = colors[widget.index % colors.length];
    final isAktif = widget.hafta.aktifmi ?? false;

    // Responsive boyutlar
    final borderRadius = isSmallScreen ? 16.0 : 20.0;
    final iconSize = isSmallScreen ? 28.0 : (isMediumScreen ? 30.0 : 32.0);
    final titleSize = isSmallScreen ? 18.0 : (isMediumScreen ? 19.0 : 20.0);
    final contentPadding = isSmallScreen
        ? 12.0
        : (isMediumScreen ? 14.0 : 16.0);
    final iconPadding = isSmallScreen ? 10.0 : 12.0;
    final spacing = isSmallScreen ? 8.0 : 12.0;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (widget.index * 50)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(opacity: value, child: child),
        );
      },
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTapDown: (_) => _controller.forward(),
          onTapUp: (_) => _controller.reverse(),
          onTapCancel: () => _controller.reverse(),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ChangeNotifierProvider.value(
                  value: haftaProvider,
                  child: HaftaPage(
                    hafta: widget.hafta,
                    sinifId: widget.sinifId,
                  ),
                ),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              boxShadow: [
                BoxShadow(
                  color: gradientColors[0].withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: Stack(
                children: [
                  // Decorative circle
                  Positioned(
                    top: isSmallScreen ? -15 : -20,
                    right: isSmallScreen ? -15 : -20,
                    child: Container(
                      width: isSmallScreen ? 60.0 : 80.0,
                      height: isSmallScreen ? 60.0 : 80.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  // Aktif badge
                  if (isAktif)
                    Positioned(
                      top: isSmallScreen ? 6 : 8,
                      right: isSmallScreen ? 6 : 8,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isSmallScreen ? 6 : 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(
                            isSmallScreen ? 10 : 12,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star,
                              size: isSmallScreen ? 10 : 12,
                              color: Colors.white,
                            ),
                            SizedBox(width: isSmallScreen ? 2 : 4),
                            Text(
                              'Aktif',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isSmallScreen ? 9 : 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  // Content
                  Padding(
                    padding: EdgeInsets.all(contentPadding),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Week icon
                        Container(
                          padding: EdgeInsets.all(iconPadding),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(
                              isSmallScreen ? 14 : 16,
                            ),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.calendar_month,
                            color: Colors.white,
                            size: iconSize,
                          ),
                        ),
                        SizedBox(height: spacing),
                        // Week number
                        Text(
                          'Hafta ${widget.hafta.id}',
                          style: TextStyle(
                            fontSize: titleSize,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),

                        SizedBox(height: spacing * 0.67),
                        // Student count
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isSmallScreen ? 9 : 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(
                              isSmallScreen ? 8 : 10,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.people_outline,
                                color: Colors.white,
                                size: isSmallScreen ? 12 : 14,
                              ),
                              SizedBox(width: isSmallScreen ? 6 : 9),
                              Text(
                                '${widget.hafta.imzaAtanOgrenciIdleri.length} İmza',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isSmallScreen ? 10 : 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
