import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../utils/theme.dart';
import '../utils/advanced_animations.dart';
import '../models/movie.dart';
import 'dart:math' as math;

class AdvancedMovieCard extends StatefulWidget {
  final Movie movie;
  final VoidCallback onTap;
  final int index;

  const AdvancedMovieCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.index = 0,
  });

  @override
  State<AdvancedMovieCard> createState() => _AdvancedMovieCardState();
}

class _AdvancedMovieCardState extends State<AdvancedMovieCard>
    with TickerProviderStateMixin {
  late AnimationController _hoverController;
  late AnimationController _glowController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  late Animation<double> _glowAnimation;

  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _glowController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    ));

    _elevationAnimation = Tween<double>(
      begin: 5.0,
      end: 20.0,
    ).animate(CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    ));

    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));

    _glowController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _handleHover(bool isHovered) {
    setState(() {
      _isHovered = isHovered;
    });

    if (isHovered) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _handleHover(true),
      onExit: (_) => _handleHover(false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: Listenable.merge([_hoverController, _glowController]),
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: AdvancedAnimations.neonPulse(
                glowColor: AppTheme.neonCyan,
                maxGlow: 15.0 * _glowAnimation.value,
                child: Container(
                  height: 280,
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.neonCyan.withOpacity(0.3 * _elevationAnimation.value / 20),
                        blurRadius: _elevationAnimation.value,
                        spreadRadius: _elevationAnimation.value / 4,
                        offset: Offset(0, _elevationAnimation.value / 2),
                      ),
                      if (_isHovered) ...[
                        BoxShadow(
                          color: AppTheme.neonPink.withOpacity(0.2),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Movie poster with parallax effect
                        Transform.translate(
                          offset: Offset(0, _isHovered ? -10 : 0),
                          child: CachedNetworkImage(
                            imageUrl: widget.movie.poster != 'N/A' 
                                ? widget.movie.poster 
                                : '',
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              decoration: BoxDecoration(
                                gradient: AppTheme.secondaryGradient,
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.neonCyan),
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              decoration: BoxDecoration(
                                gradient: AppTheme.secondaryGradient,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.movie,
                                  size: 50,
                                  color: Colors.white54,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Animated gradient overlay
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                              stops: [0.4, 1.0],
                            ),
                          ),
                        ),

                        // Holographic effect when hovered
                        if (_isHovered)
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppTheme.neonCyan.withOpacity(0.2),
                                  Colors.transparent,
                                  AppTheme.neonPink.withOpacity(0.2),
                                ],
                                transform: GradientRotation(_glowAnimation.value * math.pi),
                              ),
                            ),
                          ),

                        // Movie info with advanced text animations
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Title with glitch effect on hover
                                _isHovered
                                    ? AdvancedAnimations.glitchText(
                                        text: widget.movie.title,
                                        style: AppTheme.titleMedium.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        widget.movie.title,
                                        style: AppTheme.titleMedium.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),

                                const SizedBox(height: 8),

                                // Year and rating with morphing containers
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    AdvancedAnimations.morphingContainer(
                                      duration: const Duration(milliseconds: 800),
                                      startColor: Colors.transparent,
                                      endColor: AppTheme.neonGold.withOpacity(0.2),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        child: Text(
                                          widget.movie.year,
                                          style: AppTheme.bodyMedium.copyWith(
                                            color: AppTheme.neonGold,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),

                                    if (widget.movie.imdbRating != null &&
                                        widget.movie.imdbRating != 'N/A')
                                      AdvancedAnimations.morphingContainer(
                                        duration: const Duration(milliseconds: 1000),
                                        startColor: Colors.transparent,
                                        endColor: AppTheme.neonCyan.withOpacity(0.2),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.star,
                                                size: 16,
                                                color: AppTheme.neonCyan,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                widget.movie.imdbRating!,
                                                style: AppTheme.bodyMedium.copyWith(
                                                  color: AppTheme.neonCyan,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Scan line effect when hovered
                        if (_isHovered)
                          AdvancedAnimations.scanLines(
                            duration: const Duration(seconds: 2),
                            lineColor: AppTheme.neonCyan,
                            child: Container(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: widget.index * 100))
        .fadeIn(duration: 800.ms, curve: Curves.easeOutCubic)
        .slideY(
          begin: 0.3,
          end: 0,
          duration: 800.ms,
          curve: Curves.easeOutCubic,
        )
        .scale(
          begin: const Offset(0.8, 0.8),
          end: const Offset(1.0, 1.0),
          duration: 800.ms,
          curve: Curves.elasticOut,
        );
  }
}