import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../utils/theme.dart';
import '../widgets/common_widgets.dart';
import '../models/movie.dart';
import '../services/omdb_service.dart';
import 'movie_detail_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final OMDbService _omdbService = OMDbService();
  final PageController _pageController = PageController(viewportFraction: 0.8);

  List<Movie> _searchResults = [];
  List<Movie> _trendingMovies = [];
  bool _isSearching = false;
  bool _isLoadingTrending = true;
  String _searchQuery = '';

  late AnimationController _searchAnimationController;
  late Animation<double> _searchBarAnimation;

  int _currentCarouselIndex = 0;

  @override
  void initState() {
    super.initState();

    _searchAnimationController = AnimationController(
      duration: AppAnimations.medium,
      vsync: this,
    );

    _searchBarAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _searchAnimationController,
        curve: Curves.easeOut,
      ),
    );

    _loadTrendingMovies();
    _searchAnimationController.forward();
  }

  Future<void> _loadTrendingMovies() async {
    try {
      final trending = await _omdbService.getTrendingMovies();
      if (mounted) {
        setState(() {
          _trendingMovies = trending;
          _isLoadingTrending = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingTrending = false;
        });
      }
    }
  }

  Future<void> _searchMovies(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _searchQuery = '';
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _searchQuery = query;
    });

    try {
      final searchResponse = await _omdbService.searchMovies(query);
      if (mounted) {
        setState(() {
          _searchResults = searchResponse.movies;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _searchResults = [];
          _isSearching = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.lg),
                _buildSearchBar(),
                const SizedBox(height: AppSpacing.xl),

                if (_searchQuery.isEmpty) ...[
                  _buildTrendingSection(),
                  const SizedBox(height: AppSpacing.xl),
                  _buildGenreSection(),
                ] else ...[
                  _buildSearchResults(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: ShaderMask(
        shaderCallback: (bounds) =>
            AppTheme.primaryGradient.createShader(bounds),
        child: Text(
          'MovieVerse',
          style: AppTheme.headlineMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      actions: [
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
            child: const Icon(Icons.favorite, color: AppTheme.neonPink),
          ),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FavoritesScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return AnimatedBuilder(
      animation: _searchBarAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _searchBarAnimation.value,
          child: GlassmorphicContainer(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            borderRadius: 25,
            child: TextField(
              controller: _searchController,
              style: AppTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: 'Search movies, series, actors...',
                prefixIcon: Icon(
                  Icons.search,
                  color: AppTheme.neonCyan.withOpacity(0.8),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: AppTheme.neonPink.withOpacity(0.8),
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _searchMovies('');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                  horizontal: AppSpacing.sm,
                ),
              ),
              onChanged: (value) => _searchMovies(value),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrendingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trending Now',
          style: AppTheme.headlineMedium.copyWith(color: AppTheme.neonCyan),
        ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.3, end: 0),

        const SizedBox(height: AppSpacing.lg),

        _isLoadingTrending ? _buildTrendingShimmer() : _buildTrendingCarousel(),
      ],
    );
  }

  Widget _buildTrendingCarousel() {
    if (_trendingMovies.isEmpty) {
      return const Center(child: Text('No trending movies available'));
    }

    return Column(
      children: [
        SizedBox(
          height: 400,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentCarouselIndex = index;
              });
            },
            itemCount: _trendingMovies.length,
            itemBuilder: (context, index) {
              final movie = _trendingMovies[index];
              return _buildTrendingMovieCard(movie, index);
            },
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // Carousel indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _trendingMovies.asMap().entries.map((entry) {
            return Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentCarouselIndex == entry.key
                    ? AppTheme.neonCyan
                    : AppTheme.neonCyan.withOpacity(0.3),
                boxShadow: _currentCarouselIndex == entry.key
                    ? [
                        BoxShadow(
                          color: AppTheme.neonCyan.withOpacity(0.6),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTrendingMovieCard(Movie movie, int index) {
    return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MovieDetailScreen(movie: movie),
            ),
          ),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            child: NeonGlowContainer(
              glowColor: AppTheme.neonCyan,
              glowRadius: 15,
              borderRadius: 20,
              child: Stack(
                children: [
                  // Movie poster
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CachedNetworkImage(
                      imageUrl: movie.poster != 'N/A' ? movie.poster : '',
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const ShimmerPlaceholder(
                        width: double.infinity,
                        height: double.infinity,
                        borderRadius: 20,
                      ),
                      errorWidget: (context, url, error) => Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: AppTheme.secondaryGradient,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.movie,
                            size: 80,
                            color: Colors.white54,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.8),
                        ],
                      ),
                    ),
                  ),

                  // Movie info
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          style: AppTheme.titleLarge.copyWith(
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 4),

                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: AppTheme.neonGold,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              movie.year,
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.neonGold,
                              ),
                            ),
                            const Spacer(),
                            if (movie.imdbRating != null &&
                                movie.imdbRating != 'N/A')
                              Row(
                                children: [
                                  Icon(
                                    Icons.star,
                                    size: 14,
                                    color: AppTheme.neonGold,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    movie.imdbRating!,
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: AppTheme.neonGold,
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
                ],
              ),
            ),
          ),
        )
        .animate(delay: Duration(milliseconds: index * 100))
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.3, end: 0);
  }

  Widget _buildTrendingShimmer() {
    return SizedBox(
      height: 400,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        itemBuilder: (context, index) {
          return Container(
            width: 280,
            margin: const EdgeInsets.only(right: 16),
            child: const ShimmerPlaceholder(
              width: 280,
              height: 400,
              borderRadius: 20,
            ),
          );
        },
      ),
    );
  }

  Widget _buildGenreSection() {
    final genres = [
      {
        'name': 'Action',
        'color': AppTheme.neonCyan,
        'icon': Icons.local_fire_department,
      },
      {
        'name': 'Comedy',
        'color': AppTheme.neonGold,
        'icon': Icons.sentiment_very_satisfied,
      },
      {
        'name': 'Drama',
        'color': AppTheme.neonPink,
        'icon': Icons.theater_comedy,
      },
      {
        'name': 'Horror',
        'color': AppTheme.neonPurple,
        'icon': Icons.psychology,
      },
      {
        'name': 'Sci-Fi',
        'color': AppTheme.neonGreen,
        'icon': Icons.rocket_launch,
      },
      {'name': 'Romance', 'color': AppTheme.neonPink, 'icon': Icons.favorite},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Animated title
        Text(
              'Browse by Genre',
              style: AppTheme.headlineMedium.copyWith(
                color: AppTheme.neonPink,
                fontWeight: FontWeight.w900,
              ),
            )
            .animate()
            .fadeIn(duration: 800.ms)
            .slideX(begin: -0.3, end: 0)
            .shimmer(duration: 2000.ms, color: AppTheme.neonPink),

        const SizedBox(height: AppSpacing.lg),

        // Enhanced genre grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2.5,
          ),
          itemCount: genres.length,
          itemBuilder: (context, index) {
            final genre = genres[index];
            return _buildEnhancedGenreCard(genre, index);
          },
        ),
      ],
    );
  }

  Widget _buildEnhancedGenreCard(Map<String, dynamic> genre, int index) {
    return GestureDetector(
      onTap: () {
        _searchController.text = genre['name'];
        _searchMovies(genre['name']);
      },
      child:
          Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      genre['color'].withOpacity(0.3),
                      genre['color'].withOpacity(0.1),
                      Colors.transparent,
                    ],
                  ),
                  border: Border.all(
                    color: genre['color'].withOpacity(0.6),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: genre['color'].withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Animated icon
                      Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  genre['color'].withOpacity(0.8),
                                  genre['color'].withOpacity(0.3),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: genre['color'].withOpacity(0.5),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Icon(
                              genre['icon'],
                              color: Colors.white,
                              size: 22,
                            ),
                          )
                          .animate(
                            delay: Duration(milliseconds: 200 + index * 100),
                          )
                          .scale(
                            begin: const Offset(0.5, 0.5),
                            end: const Offset(1.0, 1.0),
                            duration: 600.ms,
                            curve: Curves.elasticOut,
                          )
                          .fadeIn(duration: 400.ms),

                      const SizedBox(width: 12),

                      // Genre text
                      Expanded(
                        child:
                            Text(
                                  genre['name'],
                                  style: AppTheme.titleMedium.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                )
                                .animate(
                                  delay: Duration(
                                    milliseconds: 300 + index * 100,
                                  ),
                                )
                                .fadeIn(duration: 500.ms)
                                .slideX(begin: 0.3, end: 0),
                      ),

                      // Arrow
                      Icon(
                            Icons.arrow_forward_ios,
                            color: genre['color'].withOpacity(0.8),
                            size: 16,
                          )
                          .animate(
                            delay: Duration(milliseconds: 400 + index * 100),
                          )
                          .fadeIn(duration: 400.ms)
                          .slideX(begin: 0.5, end: 0)
                          .then(delay: 1000.ms)
                          .shimmer(duration: 2000.ms, color: genre['color']),
                    ],
                  ),
                ),
              )
              .animate(delay: Duration(milliseconds: index * 150))
              .fadeIn(duration: 800.ms)
              .slideY(
                begin: 0.3,
                end: 0,
                duration: 600.ms,
                curve: Curves.easeOutCubic,
              )
              .scale(
                begin: const Offset(0.8, 0.8),
                end: const Offset(1.0, 1.0),
                duration: 600.ms,
                curve: Curves.easeOutCubic,
              ),
    );
  }

  Widget _buildSearchResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Search Results',
              style: AppTheme.headlineMedium.copyWith(color: AppTheme.neonGold),
            ),
            const Spacer(),
            if (_isSearching)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.neonCyan),
                ),
              ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        if (_searchResults.isEmpty && !_isSearching)
          Center(
            child: Column(
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.white38),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'No movies found for "$_searchQuery"',
                  style: AppTheme.bodyLarge.copyWith(color: Colors.white54),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.7,
            ),
            itemCount: _searchResults.length,
            itemBuilder: (context, index) {
              return _buildMovieCard(_searchResults[index], index);
            },
          ),
      ],
    );
  }

  Widget _buildMovieCard(Movie movie, int index) {
    return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MovieDetailScreen(movie: movie),
            ),
          ),
          child: NeonGlowContainer(
            glowColor: AppTheme.neonCyan,
            glowRadius: 8,
            borderRadius: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: ClipRRect(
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
                ),

                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            movie.title,
                            style: AppTheme.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        const SizedBox(height: 2),

                        Text(
                          movie.year,
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.neonGold,
                            fontSize: 11,
                          ),
                        ),

                        const SizedBox(height: 4),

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
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
        .animate(delay: Duration(milliseconds: index * 100))
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.2, end: 0);
  }
}
