import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/theme.dart';
import '../widgets/common_widgets.dart';
import '../models/movie.dart';
import '../services/favorites_service.dart';
import '../services/omdb_service.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final FavoritesService _favoritesService = FavoritesService();
  final OMDbService _omdbService = OMDbService();

  late AnimationController _fadeController;
  late AnimationController _parallaxController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _parallaxAnimation;

  bool _isFavorite = false;
  double _scrollOffset = 0.0;
  Movie? _detailedMovie;
  bool _isLoadingDetails = false;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: AppAnimations.medium,
      vsync: this,
    );

    _parallaxController = AnimationController(
      duration: AppAnimations.slow,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _parallaxAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _parallaxController, curve: Curves.easeOut),
        );

    _scrollController.addListener(_onScroll);
    _checkFavoriteStatus();
    _loadDetailedMovieData();

    // Start animations
    Future.delayed(const Duration(milliseconds: 100), () {
      _fadeController.forward();
      _parallaxController.forward();
    });
  }

  Future<void> _loadDetailedMovieData() async {
    setState(() {
      _isLoadingDetails = true;
    });

    try {
      final detailedMovie = await _omdbService.getMovieDetails(
        widget.movie.imdbID,
      );
      setState(() {
        _detailedMovie = detailedMovie;
        _isLoadingDetails = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingDetails = false;
      });
      print('Error loading detailed movie data: $e');
    }
  }

  Movie get currentMovie => _detailedMovie ?? widget.movie;

  Color _getMetascoreColor(String metascore) {
    final score = int.tryParse(metascore);
    if (score == null) return Colors.grey;

    if (score >= 75) return Colors.green;
    if (score >= 60) return Colors.yellow.shade700;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = _scrollController.offset;
    });
  }

  Future<void> _checkFavoriteStatus() async {
    final isFav = await _favoritesService.isFavorite(widget.movie.imdbID);
    setState(() {
      _isFavorite = isFav;
    });
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      await _favoritesService.removeFromFavorites(widget.movie.imdbID);
    } else {
      await _favoritesService.addToFavorites(widget.movie);
    }

    setState(() {
      _isFavorite = !_isFavorite;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFavorite ? 'Added to favorites' : 'Removed from favorites',
        ),
        backgroundColor: AppTheme.neonCyan.withOpacity(0.8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _fadeController.dispose();
    _parallaxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [_buildHeroSection(), _buildMovieDetails()],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withOpacity(0.3),
          border: Border.all(
            color: AppTheme.neonCyan.withOpacity(0.6),
            width: 1,
          ),
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withOpacity(0.3),
            border: Border.all(
              color: _isFavorite
                  ? AppTheme.neonPink
                  : AppTheme.neonPink.withOpacity(0.6),
              width: 1,
            ),
          ),
          child: IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? AppTheme.neonPink : Colors.white,
            ),
            onPressed: _toggleFavorite,
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildHeroSection() {
    final screenHeight = MediaQuery.of(context).size.height;
    final expandedHeight = screenHeight * 0.5; // 50% of screen height

    return SliverAppBar(
      expandedHeight: expandedHeight.clamp(350.0, 500.0),
      pinned: false,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            // Parallax poster background
            Transform.translate(
              offset: Offset(0, _scrollOffset * 0.5),
              child: Container(
                width: double.infinity,
                height: expandedHeight + 100,
                child: CachedNetworkImage(
                  imageUrl: currentMovie.poster != 'N/A'
                      ? currentMovie.poster
                      : '',
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.secondaryGradient,
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.secondaryGradient,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.movie,
                        size: 100,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Gradient overlays
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.9),
                  ],
                ),
              ),
            ),

            // Movie title and rating
            Positioned(
              bottom: 40,
              left: 16,
              right: 16,
              child: SlideTransition(
                position: _parallaxAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentMovie.title,
                        style: AppTheme.headlineLarge.copyWith(
                          fontSize: MediaQuery.of(context).size.width < 360
                              ? 24
                              : 32,
                          fontWeight: FontWeight.w900,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.8),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 8),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (currentMovie.imdbRating != null &&
                              currentMovie.imdbRating != 'N/A') ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: AppTheme.primaryGradient,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    currentMovie.imdbRating!,
                                    style: AppTheme.labelLarge.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                          ],

                          // Metascore badge
                          if (currentMovie.metascore != null &&
                              currentMovie.metascore != 'N/A') ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: _getMetascoreColor(
                                  currentMovie.metascore!,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'M',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    currentMovie.metascore!,
                                    style: AppTheme.labelLarge.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                          ],

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppTheme.neonGold.withOpacity(0.8),
                              ),
                            ),
                            child: Text(
                              currentMovie.year,
                              style: AppTheme.labelLarge.copyWith(
                                color: AppTheme.neonGold,
                              ),
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppTheme.neonPink.withOpacity(0.8),
                              ),
                            ),
                            child: Text(
                              currentMovie.type.toUpperCase(),
                              style: AppTheme.labelLarge.copyWith(
                                color: AppTheme.neonPink,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovieDetails() {
    return SliverToBoxAdapter(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.backgroundGradient,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Padding(
          padding: EdgeInsets.all(
            MediaQuery.of(context).size.width < 360
                ? AppSpacing.md
                : AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Loading indicator for detailed data
              if (_isLoadingDetails)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.neonCyan,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Loading detailed information...',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.neonCyan,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Plot section
              if (currentMovie.plot != null && currentMovie.plot != 'N/A')
                _buildSection(
                  'Plot',
                  currentMovie.plot!,
                  Icons.description,
                  AppTheme.neonCyan,
                ),

              // Cast & Crew
              if (currentMovie.actors != null && currentMovie.actors != 'N/A')
                _buildSection(
                  'Cast',
                  currentMovie.actors!,
                  Icons.people,
                  AppTheme.neonPink,
                ),

              if (currentMovie.director != null &&
                  currentMovie.director != 'N/A')
                _buildSection(
                  'Director',
                  currentMovie.director!,
                  Icons.movie,
                  AppTheme.neonGold,
                ),

              if (currentMovie.writer != null && currentMovie.writer != 'N/A')
                _buildSection(
                  'Writer',
                  currentMovie.writer!,
                  Icons.edit,
                  AppTheme.neonPurple,
                ),

              // Awards section
              if (currentMovie.awards != null && currentMovie.awards != 'N/A')
                _buildSection(
                  'Awards',
                  currentMovie.awards!,
                  Icons.emoji_events,
                  AppTheme.neonGold,
                ),

              // Production info
              if (currentMovie.production != null &&
                  currentMovie.production != 'N/A')
                _buildSection(
                  'Production',
                  currentMovie.production!,
                  Icons.business,
                  AppTheme.neonCyan,
                ),

              // Ratings section
              if (currentMovie.ratings != null &&
                  currentMovie.ratings!.isNotEmpty)
                _buildRatingsSection(),

              // Movie Details
              _buildDetailsGrid(),

              // Box office info
              _buildBoxOfficeSection(),

              // Action buttons
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    String title,
    String content,
    IconData icon,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Text(
              title,
              style: AppTheme.titleLarge.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        GlassmorphicContainer(
          padding: const EdgeInsets.all(AppSpacing.md),
          borderColor: color,
          child: Text(content, style: AppTheme.bodyLarge.copyWith(height: 1.6)),
        ),

        const SizedBox(height: AppSpacing.lg),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildDetailsGrid() {
    final details = [
      if (currentMovie.genre != null && currentMovie.genre != 'N/A')
        {
          'label': 'Genre',
          'value': currentMovie.genre!,
          'icon': Icons.category,
        },
      if (currentMovie.runtime != null && currentMovie.runtime != 'N/A')
        {
          'label': 'Runtime',
          'value': currentMovie.runtime!,
          'icon': Icons.schedule,
        },
      if (currentMovie.released != null && currentMovie.released != 'N/A')
        {
          'label': 'Released',
          'value': currentMovie.released!,
          'icon': Icons.event,
        },
      if (currentMovie.rated != null && currentMovie.rated != 'N/A')
        {
          'label': 'Rated',
          'value': currentMovie.rated!,
          'icon': Icons.star_rate,
        },
      if (currentMovie.language != null && currentMovie.language != 'N/A')
        {
          'label': 'Language',
          'value': currentMovie.language!,
          'icon': Icons.language,
        },
      if (currentMovie.country != null && currentMovie.country != 'N/A')
        {
          'label': 'Country',
          'value': currentMovie.country!,
          'icon': Icons.flag,
        },
      if (currentMovie.totalSeasons != null &&
          currentMovie.totalSeasons != 'N/A')
        {
          'label': 'Seasons',
          'value': currentMovie.totalSeasons!,
          'icon': Icons.tv,
        },
    ];

    if (details.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.info, color: AppTheme.neonPurple, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Details',
              style: AppTheme.titleLarge.copyWith(
                color: AppTheme.neonPurple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.of(context).size.width < 360 ? 1 : 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: MediaQuery.of(context).size.width < 360
                ? 5.0
                : 2.5,
          ),
          itemCount: details.length,
          itemBuilder: (context, index) {
            final detail = details[index];
            return NeonGlowContainer(
              glowColor: AppTheme.neonPurple,
              glowRadius: 5,
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        detail['icon'] as IconData,
                        color: AppTheme.neonPurple,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          detail['label'] as String,
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.neonPurple,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail['value'] as String,
                    style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: AppSpacing.lg),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildRatingsSection() {
    if (currentMovie.ratings == null || currentMovie.ratings!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.star_rate, color: AppTheme.neonGold, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Ratings',
              style: AppTheme.titleLarge.copyWith(
                color: AppTheme.neonGold,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        GlassmorphicContainer(
          padding: const EdgeInsets.all(AppSpacing.md),
          borderColor: AppTheme.neonGold,
          child: Column(
            children: currentMovie.ratings!.map((rating) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      rating.source,
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: AppTheme.neonGold.withOpacity(0.2),
                        border: Border.all(
                          color: AppTheme.neonGold.withOpacity(0.5),
                        ),
                      ),
                      child: Text(
                        rating.value,
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.neonGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: AppSpacing.lg),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildBoxOfficeSection() {
    final hasBoxOfficeData =
        (currentMovie.boxOffice != null && currentMovie.boxOffice != 'N/A') ||
        (currentMovie.imdbVotes != null && currentMovie.imdbVotes != 'N/A');

    if (!hasBoxOfficeData) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.attach_money, color: AppTheme.neonGreen, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Box Office & Stats',
              style: AppTheme.titleLarge.copyWith(
                color: AppTheme.neonGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        GlassmorphicContainer(
          padding: const EdgeInsets.all(AppSpacing.md),
          borderColor: AppTheme.neonGreen,
          child: Column(
            children: [
              if (currentMovie.boxOffice != null &&
                  currentMovie.boxOffice != 'N/A')
                _buildBoxOfficeItem(
                  'Box Office',
                  currentMovie.boxOffice!,
                  Icons.monetization_on,
                ),

              if (currentMovie.imdbVotes != null &&
                  currentMovie.imdbVotes != 'N/A')
                _buildBoxOfficeItem(
                  'IMDb Votes',
                  currentMovie.imdbVotes!,
                  Icons.how_to_vote,
                ),

              if (currentMovie.dvd != null && currentMovie.dvd != 'N/A')
                _buildBoxOfficeItem(
                  'DVD Release',
                  currentMovie.dvd!,
                  Icons.album,
                ),

              if (currentMovie.website != null && currentMovie.website != 'N/A')
                _buildBoxOfficeItem(
                  'Website',
                  currentMovie.website!,
                  Icons.web,
                ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.lg),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildBoxOfficeItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.neonGreen, size: 16),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.neonGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                Text(value, style: AppTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
          children: [
            // IMDb button
            AnimatedGradientButton(
              text: 'View on IMDb',
              width: double.infinity,
              height: 55,
              gradientColors: const [AppTheme.neonCyan, AppTheme.neonPink],
              onPressed: () => _launchIMDb(),
            ),

            const SizedBox(height: AppSpacing.md),

            // Share button
            AnimatedGradientButton(
              text: 'Share Movie',
              width: double.infinity,
              height: 55,
              gradientColors: const [AppTheme.neonGold, AppTheme.neonPurple],
              onPressed: () => _shareMovie(),
            ),
          ],
        )
        .animate(delay: 400.ms)
        .fadeIn(duration: 600.ms)
        .slideY(begin: 0.3, end: 0);
  }

  Future<void> _launchIMDb() async {
    final url = Uri.parse('https://www.imdb.com/title/${widget.movie.imdbID}/');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _shareMovie() {
    // Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Share functionality would be implemented here'),
        backgroundColor: AppTheme.neonGold.withOpacity(0.8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
