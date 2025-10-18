import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../utils/theme.dart';
import '../widgets/common_widgets.dart';
import '../models/movie.dart';
import '../services/favorites_service.dart';
import 'movie_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with TickerProviderStateMixin {
  final FavoritesService _favoritesService = FavoritesService();
  
  List<Movie> _favorites = [];
  bool _isLoading = true;
  
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: AppAnimations.medium,
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    ));
    
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favorites = await _favoritesService.getFavorites();
    setState(() {
      _favorites = favorites;
      _isLoading = false;
    });
    _fadeController.forward();
  }

  Future<void> _removeFromFavorites(Movie movie) async {
    await _favoritesService.removeFromFavorites(movie.imdbID);
    setState(() {
      _favorites.removeWhere((fav) => fav.imdbID == movie.imdbID);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${movie.title} removed from favorites'),
        backgroundColor: AppTheme.neonPink.withOpacity(0.8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: Colors.white,
          onPressed: () async {
            await _favoritesService.addToFavorites(movie);
            _loadFavorites();
          },
        ),
      ),
    );
  }

  Future<void> _clearAllFavorites() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: AppTheme.neonPink.withOpacity(0.6),
            width: 1,
          ),
        ),
        title: Text(
          'Clear All Favorites',
          style: AppTheme.titleLarge.copyWith(
            color: AppTheme.neonPink,
          ),
        ),
        content: Text(
          'Are you sure you want to remove all movies from your favorites? This action cannot be undone.',
          style: AppTheme.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTheme.labelLarge.copyWith(
                color: Colors.white70,
              ),
            ),
          ),
          AnimatedGradientButton(
            text: 'Clear All',
            onPressed: () async {
              Navigator.pop(context);
              await _favoritesService.clearFavorites();
              setState(() {
                _favorites = [];
              });
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('All favorites cleared'),
                  backgroundColor: AppTheme.neonPink.withOpacity(0.8),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
            gradientColors: const [AppTheme.neonPink, AppTheme.neonPurple],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: _isLoading
              ? _buildLoadingState()
              : _favorites.isEmpty
                  ? _buildEmptyState()
                  : _buildFavoritesList(),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Row(
        children: [
          Icon(
            Icons.favorite,
            color: AppTheme.neonPink,
            size: 28,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'My Favorites',
            style: AppTheme.headlineMedium.copyWith(
              color: AppTheme.neonPink,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        if (_favorites.isNotEmpty)
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.neonPink.withOpacity(0.6),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.clear_all,
                color: AppTheme.neonPink,
                size: 20,
              ),
            ),
            onPressed: _clearAllFavorites,
          ),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NeonGlowContainer(
            glowColor: AppTheme.neonCyan,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.neonCyan),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Loading favorites...',
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.neonCyan,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              NeonGlowContainer(
                glowColor: AppTheme.neonPink,
                glowRadius: 30,
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Icon(
                  Icons.favorite_border,
                  size: 80,
                  color: AppTheme.neonPink,
                ),
              ),
              
              const SizedBox(height: AppSpacing.xl),
              
              Text(
                'No Favorites Yet',
                style: AppTheme.headlineMedium.copyWith(
                  color: AppTheme.neonPink,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: AppSpacing.md),
              
              Text(
                'Start exploring movies and add them to your favorites to see them here.',
                style: AppTheme.bodyLarge.copyWith(
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: AppSpacing.xl),
              
              AnimatedGradientButton(
                text: 'Explore Movies',
                onPressed: () => Navigator.pop(context),
                gradientColors: const [AppTheme.neonPink, AppTheme.neonCyan],
                width: 200,
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 800.ms)
        .slideY(begin: 0.3, end: 0);
  }

  Widget _buildFavoritesList() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats header
            GlassmorphicContainer(
              padding: const EdgeInsets.all(AppSpacing.md),
              borderColor: AppTheme.neonPink,
              child: Row(
                children: [
                  Icon(
                    Icons.movie_filter,
                    color: AppTheme.neonPink,
                    size: 24,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '${_favorites.length} Movies',
                    style: AppTheme.titleLarge.copyWith(
                      color: AppTheme.neonPink,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Swipe to remove',
                    style: AppTheme.bodyMedium.copyWith(
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            // Favorites grid
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.7,
                ),
                itemCount: _favorites.length,
                itemBuilder: (context, index) {
                  return _buildFavoriteCard(_favorites[index], index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoriteCard(Movie movie, int index) {
    return Dismissible(
      key: Key(movie.imdbID),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [
              AppTheme.neonPink.withOpacity(0.8),
              AppTheme.neonPurple.withOpacity(0.8),
            ],
          ),
        ),
        child: const Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(
              Icons.delete,
              color: Colors.white,
              size: 30,
            ),
          ),
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppTheme.surfaceColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: AppTheme.neonPink.withOpacity(0.6),
                width: 1,
              ),
            ),
            title: Text(
              'Remove from Favorites',
              style: AppTheme.titleLarge.copyWith(
                color: AppTheme.neonPink,
              ),
            ),
            content: Text(
              'Remove "${movie.title}" from your favorites?',
              style: AppTheme.bodyLarge,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Cancel',
                  style: AppTheme.labelLarge.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  'Remove',
                  style: AppTheme.labelLarge.copyWith(
                    color: AppTheme.neonPink,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) => _removeFromFavorites(movie),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MovieDetailScreen(movie: movie),
          ),
        ),
        child: NeonGlowContainer(
          glowColor: AppTheme.neonPink,
          glowRadius: 8,
          borderRadius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Movie poster
              Expanded(
                flex: 3,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: movie.poster != 'N/A' ? movie.poster : '',
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const ShimmerPlaceholder(
                          width: double.infinity,
                          height: double.infinity,
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppTheme.surfaceColor,
                          child: const Center(
                            child: Icon(
                              Icons.movie,
                              color: Colors.white54,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    // Favorite indicator
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withOpacity(0.6),
                        ),
                        child: const Icon(
                          Icons.favorite,
                          color: AppTheme.neonPink,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Movie info
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 4),
                      
                      Text(
                        movie.year,
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.neonGold,
                        ),
                      ),
                      
                      const Spacer(),
                      
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppTheme.neonPink.withOpacity(0.6),
                              ),
                            ),
                            child: Text(
                              movie.type.toUpperCase(),
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.neonPink,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          
                          const Spacer(),
                          
                          if (movie.imdbRating != null && 
                              movie.imdbRating != 'N/A')
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  size: 12,
                                  color: AppTheme.neonGold,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  movie.imdbRating!,
                                  style: AppTheme.bodyMedium.copyWith(
                                    color: AppTheme.neonGold,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: index * 100))
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.2, end: 0);
  }
}