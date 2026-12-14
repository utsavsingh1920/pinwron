import 'package:flutter/material.dart';

class SplashIntro extends StatefulWidget {
  final VoidCallback onComplete;
  const SplashIntro({super.key, required this.onComplete});

  @override
  State<SplashIntro> createState() => _SplashIntroState();
}

class _SplashIntroState extends State<SplashIntro>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF18002E),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -.15),
                radius: 1.15,
                colors: [
                  Color(0xFF54208C),
                  Color(0xFF260047),
                  Color(0xFF130022),
                ],
                stops: [0, .55, 1],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _glow,
            builder: (context, child) => Positioned(
              top:
                  MediaQuery.sizeOf(context).height *
                  (.19 + _glow.value * .025),
              left: MediaQuery.sizeOf(context).width * .18,
              child: Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFB56BFF)
                          .withValues(alpha: .12 + _glow.value * .12),
                      blurRadius: 90,
                      spreadRadius: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -70,
            child: _orb(230, const Color(0xFF9B4DDB).withValues(alpha: .13)),
          ),
          Positioned(
            bottom: -100,
            left: -85,
            child: _orb(260, const Color(0xFF7C35B9).withValues(alpha: .16)),
          ),
          Center(
            child: FadeTransition(
              opacity: CurvedAnimation(parent: _intro, curve: Curves.easeOut),
              child: ScaleTransition(
                scale: Tween<double>(begin: .78, end: 1).animate(
                  CurvedAnimation(parent: _intro, curve: Curves.easeOutBack),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 174,
                      height: 174,
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(44),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .14),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFB66AFF)
                                .withValues(alpha: .22),
                            blurRadius: 42,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/logo/pinwron_app_icon.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 26),
                    const Text(
                      'PINWRON',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3.2,
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'DISCOVER  •  CREATE  •  SAVE  •  ORGANIZE',
                      style: TextStyle(
                        color: Color(0xFFDCC7F4),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.7,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            bottom: 34,
            left: 0,
            right: 0,
            child: Text(
              'YOUR IDEAS. YOUR WORLD.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFBCA5D2),
                fontSize: 9,
                letterSpacing: 2.1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _orb(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
