import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math' as math;

class AdvancedAnimations {
  // Advanced stagger animation with physics
  static Widget staggeredFadeInUp({
    required List<Widget> children,
    Duration delay = const Duration(milliseconds: 100),
    Duration duration = const Duration(milliseconds: 800),
    Curve curve = Curves.easeOutCubic,
  }) {
    return Column(
      children: children.asMap().entries.map((entry) {
        return entry.value
            .animate(delay: delay * entry.key)
            .fadeIn(duration: duration, curve: curve)
            .slideY(
              begin: 0.3,
              end: 0,
              duration: duration,
              curve: curve,
            )
            .scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1.0, 1.0),
              duration: duration,
              curve: curve,
            );
      }).toList(),
    );
  }

  // Morphing container animation
  static Widget morphingContainer({
    required Widget child,
    Duration duration = const Duration(milliseconds: 1200),
    Color startColor = Colors.transparent,
    Color endColor = Colors.blue,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween<double>(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20 * value),
            gradient: LinearGradient(
              colors: [
                Color.lerp(startColor, endColor, value)!,
                Color.lerp(startColor, endColor.withOpacity(0.3), value)!,
              ],
              transform: GradientRotation(value * math.pi * 2),
            ),
            boxShadow: [
              BoxShadow(
                color: endColor.withOpacity(0.3 * value),
                blurRadius: 20 * value,
                spreadRadius: 5 * value,
              ),
            ],
          ),
          child: child,
        );
      },
      child: child,
    );
  }

  // Particle effect background
  static Widget particleBackground({
    required Widget child,
    int particleCount = 50,
    Color particleColor = Colors.white,
  }) {
    return Stack(
      children: [
        ...List.generate(particleCount, (index) {
          return ParticleWidget(
            color: particleColor.withOpacity(0.1 + (index % 5) * 0.1),
            size: 2.0 + (index % 3),
            speed: 1.0 + (index % 4) * 0.5,
          );
        }),
        child,
      ],
    );
  }

  // Advanced 3D flip animation
  static Widget flip3D({
    required Widget front,
    required Widget back,
    bool isFlipped = false,
    Duration duration = const Duration(milliseconds: 800),
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween<double>(begin: 0.0, end: isFlipped ? 1.0 : 0.0),
      curve: Curves.easeInOutCubic,
      builder: (context, value, child) {
        if (value >= 0.5) {
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(math.pi),
            child: back,
          );
        } else {
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(value * math.pi),
            child: front,
          );
        }
      },
    );
  }

  // Liquid loading animation
  static Widget liquidLoader({
    Duration duration = const Duration(seconds: 2),
    Color color = Colors.blue,
    double size = 50.0,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        duration: duration,
        tween: Tween<double>(begin: 0.0, end: 1.0),
        builder: (context, value, child) {
          return CustomPaint(
            painter: LiquidPainter(
              animationValue: value,
              color: color,
            ),
          );
        },
      ),
    );
  }

  // Glitch text effect (simplified)
  static Widget glitchText({
    required String text,
    required TextStyle style,
  }) {
    return Stack(
      children: [
        // Original text
        Text(text, style: style),
        // Red glitch layer
        Transform.translate(
          offset: const Offset(-2, 0),
          child: Text(
            text,
            style: style.copyWith(
              color: Colors.red.withOpacity(0.3),
            ),
          ),
        ),
        // Blue glitch layer
        Transform.translate(
          offset: const Offset(2, 0),
          child: Text(
            text,
            style: style.copyWith(
              color: Colors.blue.withOpacity(0.3),
            ),
          ),
        ),
      ],
    );
  }

  // Floating elements animation
  static Widget floatingElement({
    required Widget child,
    Duration duration = const Duration(seconds: 3),
    double amplitude = 10.0,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween<double>(begin: 0.0, end: 2 * math.pi),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(
            math.sin(value) * amplitude,
            math.cos(value * 0.7) * amplitude * 0.5,
          ),
          child: child,
        );
      },
      child: child,
    );
  }

  // Neon glow pulse animation
  static Widget neonPulse({
    required Widget child,
    Color glowColor = Colors.cyan,
    Duration duration = const Duration(seconds: 2),
    double maxGlow = 20.0,
  }) {
    return TweenAnimationBuilder<double>(
      duration: duration,
      tween: Tween<double>(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        final glowValue = (math.sin(value * math.pi * 2) + 1) / 2;
        return Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: glowColor.withOpacity(0.5 * glowValue),
                blurRadius: maxGlow * glowValue,
                spreadRadius: maxGlow * glowValue * 0.3,
              ),
            ],
          ),
          child: child,
        );
      },
      child: child,
    );
  }

  // Matrix rain effect
  static Widget matrixRain({
    required Widget child,
    Duration duration = const Duration(seconds: 5),
  }) {
    return Stack(
      children: [
        ...List.generate(20, (index) {
          return MatrixColumn(
            delay: Duration(milliseconds: index * 200),
            duration: duration,
          );
        }),
        child,
      ],
    );
  }

  // Cyberpunk scan lines
  static Widget scanLines({
    required Widget child,
    Duration duration = const Duration(seconds: 3),
    Color lineColor = Colors.cyan,
  }) {
    return Stack(
      children: [
        child,
        TweenAnimationBuilder<double>(
          duration: duration,
          tween: Tween<double>(begin: 0.0, end: 1.0),
          builder: (context, value, child) {
            return CustomPaint(
              painter: ScanLinePainter(
                animationValue: value,
                lineColor: lineColor,
              ),
              size: Size.infinite,
            );
          },
        ),
      ],
    );
  }
}

// Custom particle widget
class ParticleWidget extends StatefulWidget {
  final Color color;
  final double size;
  final double speed;

  const ParticleWidget({
    super.key,
    required this.color,
    required this.size,
    required this.speed,
  });

  @override
  State<ParticleWidget> createState() => _ParticleWidgetState();
}

class _ParticleWidgetState extends State<ParticleWidget>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(seconds: (5 / widget.speed).round()),
      vsync: this,
    );

    final random = math.Random();
    _animation = Tween<Offset>(
      begin: Offset(random.nextDouble() * 2 - 1, 1.2),
      end: Offset(random.nextDouble() * 2 - 1, -1.2),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    ));

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Positioned(
          left: MediaQuery.of(context).size.width * _animation.value.dx,
          top: MediaQuery.of(context).size.height * _animation.value.dy,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(0.5),
                  blurRadius: widget.size * 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Liquid painter for loading animation
class LiquidPainter extends CustomPainter {
  final double animationValue;
  final Color color;

  LiquidPainter({required this.animationValue, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final waveHeight = size.height * 0.2;
    final waveLength = size.width;

    path.moveTo(0, size.height);

    for (double x = 0; x <= size.width; x += 1) {
      final y = size.height -
          (size.height * animationValue) +
          waveHeight *
              math.sin(2 * math.pi * x / waveLength + animationValue * 2 * math.pi);
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Matrix column effect
class MatrixColumn extends StatefulWidget {
  final Duration delay;
  final Duration duration;

  const MatrixColumn({
    super.key,
    required this.delay,
    required this.duration,
  });

  @override
  State<MatrixColumn> createState() => _MatrixColumnState();
}

class _MatrixColumnState extends State<MatrixColumn>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = Tween<double>(begin: -1.0, end: 1.0).animate(_controller);

    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.repeat();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Positioned(
          left: random.nextDouble() * MediaQuery.of(context).size.width,
          top: _animation.value * MediaQuery.of(context).size.height,
          child: Opacity(
            opacity: 0.1,
            child: Text(
              String.fromCharCode(0x30A0 + random.nextInt(96)),
              style: TextStyle(
                color: Colors.green,
                fontSize: 16,
                fontFamily: 'monospace',
              ),
            ),
          ),
        );
      },
    );
  }
}

// Scan line painter
class ScanLinePainter extends CustomPainter {
  final double animationValue;
  final Color lineColor;

  ScanLinePainter({required this.animationValue, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor.withOpacity(0.3)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final y = size.height * animationValue;

    // Main scan line
    canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);

    // Glow effect
    paint.strokeWidth = 8.0;
    paint.color = lineColor.withOpacity(0.1);
    canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);

    // Secondary lines
    for (int i = 0; i < 5; i++) {
      final offset = i * 20.0;
      if (y + offset < size.height) {
        paint.strokeWidth = 1.0;
        paint.color = lineColor.withOpacity(0.1 * (5 - i) / 5);
        canvas.drawLine(
          Offset(0, y + offset),
          Offset(size.width, y + offset),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}