import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import '../utils/theme.dart';
import '../utils/advanced_animations.dart';
// ...existing code...
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _particleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      duration: AppAnimations.splash,
      vsync: this,
    );

    _particleController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.2, 0.8, curve: Curves.elasticOut),
      ),
    );

    _startSplashAnimation();
  }

  void _startSplashAnimation() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mainController.forward();

    await Future.delayed(AppAnimations.splash);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position:
                    Tween<Offset>(
                      begin: const Offset(0, 0.1),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(parent: animation, curve: Curves.easeOut),
                    ),
                child: child,
              ),
            );
          },
          transitionDuration: AppAnimations.medium,
        ),
      );
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Stack(
          children: [
            // Optimized: Removed heavy matrix rain for better performance
            // Simplified particle background
            ...List.generate(
              isSmallScreen ? 5 : 8,
              (index) => _buildParticle(index),
            ),

            // Main content
            Center(
              child: AnimatedBuilder(
                animation: _mainController,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Optimized logo container
                          Container(
                            padding: EdgeInsets.all(
                              isSmallScreen ? AppSpacing.lg : AppSpacing.xl,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.neonCyan.withOpacity(0.1),
                                  AppTheme.neonPink.withOpacity(0.1),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.neonCyan.withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // Simplified logo text
                                Text(
                                      'MovieVerse',
                                      style: AppTheme.headlineLarge.copyWith(
                                        fontSize: isSmallScreen ? 36 : 48,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        shadows: [
                                          Shadow(
                                            color: AppTheme.neonCyan,
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                    )
                                    .animate(delay: 300.ms)
                                    .fadeIn(duration: 600.ms)
                                    .shimmer(
                                      duration: 1500.ms,
                                      color: AppTheme.neonCyan,
                                    ),

                                SizedBox(
                                  height: isSmallScreen ? 8 : AppSpacing.sm,
                                ),
                                // Simplified subtitle
                                AnimatedTextKit(
                                  animatedTexts: [
                                    TyperAnimatedText(
                                      'WIKI',
                                      textStyle: AppTheme.titleLarge.copyWith(
                                        fontSize: isSmallScreen ? 18 : 24,
                                        fontWeight: FontWeight.w300,
                                        letterSpacing: isSmallScreen ? 6 : 8,
                                        color: AppTheme.neonGold,
                                      ),
                                      speed: const Duration(milliseconds: 150),
                                    ),
                                  ],
                                  totalRepeatCount: 1,
                                ),
                              ],
                            ),
                          ),

                          SizedBox(
                            height: isSmallScreen
                                ? AppSpacing.xl
                                : AppSpacing.xxl,
                          ),
                          // Optimized loading indicator
                          AdvancedAnimations.liquidLoader(
                                duration: const Duration(seconds: 2),
                                color: AppTheme.neonPink,
                                size: isSmallScreen ? 50 : 60,
                              )
                              .animate(delay: 800.ms)
                              .fadeIn(duration: 600.ms)
                              .scale(
                                begin: const Offset(0.7, 0.7),
                                end: const Offset(1.0, 1.0),
                              ),
                          SizedBox(
                            height: isSmallScreen
                                ? AppSpacing.md
                                : AppSpacing.lg,
                          ),
                          // Simplified loading text
                          Text(
                            'Loading Cinema...',
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.neonPurple.withOpacity(0.8),
                              letterSpacing: 1.5,
                              fontSize: isSmallScreen ? 12 : 14,
                            ),
                          ).animate(delay: 1200.ms).fadeIn(duration: 800.ms),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Optimized floating elements (reduced from 8 to 4)
            ...List.generate(4, (index) {
              return Positioned(
                left: (index % 2) * MediaQuery.of(context).size.width * 0.7,
                top: (index ~/ 2) * MediaQuery.of(context).size.height * 0.6,
                child:
                    Container(
                          width: 3,
                          height: 3,
                          decoration: BoxDecoration(
                            color: [
                              AppTheme.neonCyan,
                              AppTheme.neonPink,
                              AppTheme.neonGold,
                              AppTheme.neonPurple,
                            ][index].withOpacity(0.5),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: [
                                  AppTheme.neonCyan,
                                  AppTheme.neonPink,
                                  AppTheme.neonGold,
                                  AppTheme.neonPurple,
                                ][index].withOpacity(0.2),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        )
                        .animate(delay: Duration(milliseconds: index * 300))
                        .fadeIn(duration: 800.ms)
                        .scale(
                          begin: const Offset(0, 0),
                          end: const Offset(1, 1),
                        ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildParticle(int index) {
    final random = (index * 1234567) % 1000000;
    final left = (random % 100) / 100.0 * MediaQuery.of(context).size.width;
    final animationDelay = (random % 3000).toDouble();

    return Positioned(
      left: left,
      top: -50,
      child: AnimatedBuilder(
        animation: _particleController,
        builder: (context, child) {
          final progress =
              (_particleController.value + animationDelay / 3000) % 1.0;
          final top =
              -50 + progress * (MediaQuery.of(context).size.height + 100);

          return Transform.translate(
            offset: Offset(0, top),
            child: Container(
              width: 2 + (random % 4),
              height: 2 + (random % 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: [
                  AppTheme.neonCyan,
                  AppTheme.neonPink,
                  AppTheme.neonGold,
                  AppTheme.neonPurple,
                ][random % 4].withOpacity(0.6),
                boxShadow: [
                  BoxShadow(
                    color: [
                      AppTheme.neonCyan,
                      AppTheme.neonPink,
                      AppTheme.neonGold,
                      AppTheme.neonPurple,
                    ][random % 4].withOpacity(0.8),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
