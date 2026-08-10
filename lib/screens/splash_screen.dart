import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;
import 'main_navigation_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;
  late AnimationController _progressController;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _text1Opacity;
  late Animation<double> _text1Translate;
  late Animation<double> _text2Opacity;
  late Animation<double> _text2Translate;
  late Animation<double> _exitScale;
  late Animation<double> _exitOpacity;

  @override
  void initState() {
    super.initState();

    // Pulse animation (infinite)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    // Progress bar animation
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..forward();

    // Main sequence animation
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    // 0.0 to 0.266 (0 to 0.8s of 3s)
    _logoScale =
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween(
              begin: 0.5,
              end: 1.05,
            ).chain(CurveTween(curve: Curves.easeOut)),
            weight: 60,
          ),
          TweenSequenceItem(
            tween: Tween(
              begin: 1.05,
              end: 1.0,
            ).chain(CurveTween(curve: Curves.easeOut)),
            weight: 40,
          ),
        ]).animate(
          CurvedAnimation(
            parent: _mainController,
            curve: const Interval(0.0, 0.266),
          ),
        );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.266, curve: Curves.easeOut),
      ),
    );

    // Text 1 (0.4s to 1.2s -> 0.133 to 0.4)
    _text1Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.133, 0.4, curve: Curves.easeOut),
      ),
    );
    _text1Translate = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.133, 0.4, curve: Curves.easeOut),
      ),
    );

    // Text 2 (0.6s to 1.4s -> 0.2 to 0.466)
    _text2Opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.2, 0.466, curve: Curves.easeOut),
      ),
    );
    _text2Translate = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.2, 0.466, curve: Curves.easeOut),
      ),
    );

    // Exit animation (2.5s to 3.0s -> 0.833 to 1.0)
    _exitScale = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.833, 1.0, curve: Curves.easeIn),
      ),
    );
    _exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.833, 1.0, curve: Curves.easeIn),
      ),
    );

    _mainController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              transitionDuration: const Duration(
                milliseconds: 800,
              ), // app-enter duration
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const MainNavigationScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
            ),
          );
        }
      }
    });

    _mainController.forward();
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _mainController,
        builder: (context, child) {
          return Transform.scale(
            scale: _exitScale.value,
            child: Opacity(
              opacity: _exitOpacity.value,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFF9FAFB),
                      Color(0xFFE5E7EB),
                    ], // gray-50 to gray-200
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      const Spacer(),

                      // Logo and texts
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Pulse Rings
                          AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  _buildPulseRing(_pulseController.value),
                                  _buildPulseRing(
                                    (_pulseController.value + 0.5) % 1.0,
                                  ), // 1s delay
                                ],
                              );
                            },
                          ),

                          // Main Logo
                          Transform.scale(
                            scale: _logoScale.value,
                            child: Opacity(
                              opacity: _logoOpacity.value,
                              child: Container(
                                width: 224, // sm:w-56
                                height: 224, // sm:h-56
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withAlpha(230),
                                      blurRadius: 30,
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Image.asset(
                                      'assets/images/logo.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Texts
                      Transform.translate(
                        offset: Offset(0, _text1Translate.value),
                        child: Opacity(
                          opacity: _text1Opacity.value,
                          child: const Text(
                            'الجالية اليمنية في مصر',
                            style: TextStyle(
                              fontSize: 28, // sm:text-3xl
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937), // gray-800
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Transform.translate(
                        offset: Offset(0, _text2Translate.value),
                        child: Opacity(
                          opacity: _text2Opacity.value,
                          child: const Text(
                            'YEMENI COMMUNITY IN EGYPT',
                            style: TextStyle(
                              fontSize: 14, // sm:text-base
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280), // gray-500
                              letterSpacing: 2.0, // tracking-widest
                            ),
                          ),
                        ),
                      ),

                      const Spacer(),

                      // Progress Bar
                      Transform.translate(
                        offset: Offset(0, _text2Translate.value),
                        child: Opacity(
                          opacity: _text2Opacity.value,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 48,
                            ),
                            child: AnimatedBuilder(
                              animation: _progressController,
                              builder: (context, child) {
                                final progressValue = _progressController.value;
                                return Column(
                                  children: [
                                    Container(
                                      width: 300,
                                      height: 8, // h-2
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFFD1D5DB,
                                        ), // gray-300
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: const Color(0xFFE5E7EB),
                                        ), // gray-200
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: Align(
                                          alignment: Alignment.centerRight,
                                          widthFactor: progressValue,
                                          child: Container(
                                            decoration: const BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Color(0xFFDC2626), // red-600
                                                  Colors.white,
                                                  Colors.black,
                                                ],
                                                begin: Alignment.centerLeft,
                                                end: Alignment.centerRight,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'جاري التحميل... ${(progressValue * 100).toInt()}%',
                                      style: const TextStyle(
                                        fontSize: 12, // text-xs
                                        color: Color(0xFF9CA3AF), // gray-400
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPulseRing(double animationValue) {
    // scale from 0.8 to 1.5
    final scale = 0.8 + (0.7 * animationValue);
    // opacity from 0.5 to 0.0
    final opacity = 0.5 * (1.0 - math.pow(animationValue, 2));

    return Transform.scale(
      scale: scale,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Container(
          width: 280,
          height: 280,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.white.withAlpha(200), blurRadius: 40),
            ],
          ),
        ),
      ),
    );
  }
}
