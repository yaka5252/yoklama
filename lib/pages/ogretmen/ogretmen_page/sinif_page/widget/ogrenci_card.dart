import 'package:flutter/material.dart';
import 'package:yoklama_uygulamasi/model/kayitli_ogrenci.dart';

class OgrenciCard extends StatefulWidget {
  const OgrenciCard({required this.ogrenci, required this.index});

  final KayitliOgrenci ogrenci;
  final int index;

  @override
  State<OgrenciCard> createState() => OgrenciCardState();
}

class OgrenciCardState extends State<OgrenciCard>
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
      end: 0.98,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
    final devamsizlikYuzdesi =
        ((14 - widget.ogrenci.imzaAttigiHaftaIdleri.length) / 14 * 100).toInt();

    // Responsive boyutlar
    final borderRadius = isSmallScreen ? 16.0 : 20.0;
    final avatarSize = isSmallScreen ? 50.0 : (isMediumScreen ? 55.0 : 60.0);
    final nameSize = isSmallScreen ? 16.0 : (isMediumScreen ? 17.0 : 18.0);
    final contentPadding = isSmallScreen
        ? 12.0
        : (isMediumScreen ? 14.0 : 16.0);
    final spacing = isSmallScreen ? 12.0 : 16.0;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (widget.index * 50)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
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
            // Buraya yönlendirme eklenecek
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${widget.ogrenci.isim} seçildi'),
                duration: const Duration(seconds: 1),
              ),
            );
          },
          child: Container(
            margin: EdgeInsets.only(bottom: isSmallScreen ? 10 : 12),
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
                  // Decorative circles
                  Positioned(
                    top: isSmallScreen ? -20 : -30,
                    right: isSmallScreen ? -20 : -30,
                    child: Container(
                      width: isSmallScreen ? 70.0 : 100.0,
                      height: isSmallScreen ? 70.0 : 100.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: isSmallScreen ? -15 : -20,
                    left: isSmallScreen ? -15 : -20,
                    child: Container(
                      width: isSmallScreen ? 50.0 : 70.0,
                      height: isSmallScreen ? 50.0 : 70.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: EdgeInsets.all(contentPadding),
                    child: Row(
                      children: [
                        // Avatar
                        Container(
                          width: avatarSize,
                          height: avatarSize,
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
                          child: Center(
                            child: Text(
                              widget.ogrenci.isim
                                  .split(' ')
                                  .map((e) => e[0])
                                  .take(2)
                                  .join()
                                  .toUpperCase(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isSmallScreen
                                    ? 16
                                    : (isMediumScreen ? 18 : 20),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: spacing),
                        // Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.ogrenci.isim,
                                style: TextStyle(
                                  fontSize: nameSize,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              SizedBox(height: isSmallScreen ? 3 : 4),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isSmallScreen ? 8 : 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(
                                    isSmallScreen ? 6 : 8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.badge_outlined,
                                      color: Colors.white,
                                      size: isSmallScreen ? 12 : 14,
                                    ),
                                    SizedBox(width: isSmallScreen ? 4 : 6),
                                    Text(
                                      widget.ogrenci.ogrenciNo,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: isSmallScreen ? 12 : 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: isSmallScreen ? 6 : 8),
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isSmallScreen ? 8 : 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(
                                        isSmallScreen ? 6 : 8,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.check_circle_outline,
                                          color: Colors.white,
                                          size: isSmallScreen ? 12 : 14,
                                        ),
                                        SizedBox(width: isSmallScreen ? 3 : 4),
                                        Text(
                                          '${widget.ogrenci.imzaAttigiHaftaIdleri.length}/14 İmza',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: isSmallScreen ? 11 : 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: isSmallScreen ? 6 : 8),
                                  if (devamsizlikYuzdesi > 20)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: isSmallScreen ? 6 : 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade400,
                                        borderRadius: BorderRadius.circular(
                                          isSmallScreen ? 6 : 8,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.warning_amber_rounded,
                                            color: Colors.white,
                                            size: isSmallScreen ? 10 : 12,
                                          ),
                                          SizedBox(
                                            width: isSmallScreen ? 3 : 4,
                                          ),
                                          Text(
                                            '%$devamsizlikYuzdesi',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: isSmallScreen ? 10 : 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Arrow
                        Container(
                          padding: EdgeInsets.all(isSmallScreen ? 6 : 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(
                              isSmallScreen ? 10 : 12,
                            ),
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white,
                            size: isSmallScreen ? 16 : 18,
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
