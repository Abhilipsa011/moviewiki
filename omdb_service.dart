import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class OMDbService {
  static const String _baseUrl = 'https://www.omdbapi.com/';
  static const String _apiKey = 'f142eb99'; // Replace with your actual API key
  
  // Popular movie IDs for trending carousel6`
  static const List<String> _trendingMovieIds = [
    'tt0111161', // The Shawshank Redemption
    'tt0068646', // The Godfather
    'tt0071562', // The Godfather Part II
    'tt0468569', // The Dark Knight
    'tt0050083', // 12 Angry Men
    'tt0108052', // Schindler's List
    'tt0167260', // The Lord of the Rings: The Return of the King
    'tt0110912', // Pulp Fiction
    'tt0060196', // The Good, the Bad and the Ugly
    'tt0137523', // Fight Club
    'tt0120737', // The Lord of the Rings: The Fellowship of the Ring
    'tt0109830', // Forrest Gump
    'tt1375666', // Inception
    'tt0167261', // The Lord of the Rings: The Two Towers
    'tt0080684', // Star Wars: Episode V - The Empire Strikes Back
  ];

  Future<SearchResponse> searchMovies(String query, {int page = 1}) async {
    try {
      final url = Uri.parse('$_baseUrl?apikey=$_apiKey&s=$query&page=$page');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return SearchResponse.fromJson(data);
      } else {
        throw Exception('Failed to search movies');
      }
    } catch (e) {
      throw Exception('Error searching movies: $e');
    }
  }

  Future<Movie> getMovieDetails(String imdbId) async {
    try {
      final url = Uri.parse('$_baseUrl?apikey=$_apiKey&i=$imdbId&plot=full&type=movie');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Response'] == 'True') {
          return Movie.fromJson(data);
        } else {
          throw Exception(data['Error'] ?? 'Movie not found');
        }
      } else {
        throw Exception('Failed to get movie details');
      }
    } catch (e) {
      throw Exception('Error getting movie details: $e');
    }
  }

  Future<Movie> getSeriesDetails(String imdbId) async {
    try {
      final url = Uri.parse('$_baseUrl?apikey=$_apiKey&i=$imdbId&plot=full&type=series');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Response'] == 'True') {
          return Movie.fromJson(data);
        } else {
          throw Exception(data['Error'] ?? 'Series not found');
        }
      } else {
        throw Exception('Failed to get series details');
      }
    } catch (e) {
      throw Exception('Error getting series details: $e');
    }
  }

  Future<Movie> getMovieByTitle(String title, {String? year}) async {
    try {
      var url = '$_baseUrl?apikey=$_apiKey&t=$title&plot=full';
      if (year != null) {
        url += '&y=$year';
      }
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Response'] == 'True') {
          return Movie.fromJson(data);
        } else {
          throw Exception(data['Error'] ?? 'Movie not found');
        }
      } else {
        throw Exception('Failed to get movie by title');
      }
    } catch (e) {
      throw Exception('Error getting movie by title: $e');
    }
  }

  Future<List<Movie>> getMoviesByYear(String year) async {
    try {
      final url = Uri.parse('$_baseUrl?apikey=$_apiKey&s=movie&y=$year&type=movie');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Response'] == 'True') {
          final searchResponse = SearchResponse.fromJson(data);
          
          // Get detailed information for each movie
          List<Movie> detailedMovies = [];
          for (Movie movie in searchResponse.movies.take(10)) {
            try {
              final detailedMovie = await getMovieDetails(movie.imdbID);
              detailedMovies.add(detailedMovie);
            } catch (e) {
              // Continue with other movies if one fails
              continue;
            }
          }
          
          return detailedMovies;
        } else {
          return [];
        }
      } else {
        throw Exception('Failed to get movies by year');
      }
    } catch (e) {
      throw Exception('Error getting movies by year: $e');
    }
  }

  Future<List<Movie>> getTopRatedMovies() async {
    try {
      // Using a list of known top-rated movie IDs
      final topRatedIds = [
        'tt0111161', // The Shawshank Redemption
        'tt0068646', // The Godfather
        'tt0071562', // The Godfather Part II
        'tt0468569', // The Dark Knight
        'tt0050083', // 12 Angry Men
        'tt0108052', // Schindler's List
        'tt0167260', // The Lord of the Rings: The Return of the King
        'tt0110912', // Pulp Fiction
        'tt0060196', // The Good, the Bad and the Ugly
        'tt0137523', // Fight Club
        'tt0120737', // The Lord of the Rings: The Fellowship of the Ring
        'tt0109830', // Forrest Gump
        'tt1375666', // Inception
        'tt0167261', // The Lord of the Rings: The Two Towers
        'tt0080684', // Star Wars: Episode V - The Empire Strikes Back
        'tt0073486', // One Flew Over the Cuckoo's Nest
        'tt0099685', // Goodfellas
        'tt0047478', // Seven Samurai
        'tt0114369', // Se7en
        'tt0317248', // City of God
      ];

      List<Movie> topRatedMovies = [];
      for (String movieId in topRatedIds) {
        try {
          final movie = await getMovieDetails(movieId);
          topRatedMovies.add(movie);
        } catch (e) {
          continue;
        }
      }
      
      return topRatedMovies;
    } catch (e) {
      throw Exception('Error getting top rated movies: $e');
    }
  }

  Future<List<Movie>> getRecentMovies() async {
    try {
      final currentYear = DateTime.now().year;
      final queries = ['blockbuster', 'new', 'latest', 'popular', 'trending'];
      final List<Movie> recentMovies = [];
      
      for (String query in queries) {
        try {
          final url = Uri.parse('$_baseUrl?apikey=$_apiKey&s=$query&y=$currentYear&type=movie');
          final response = await http.get(url);
          
          if (response.statusCode == 200) {
            final data = json.decode(response.body);
            if (data['Response'] == 'True') {
              final searchResponse = SearchResponse.fromJson(data);
              
              for (Movie movie in searchResponse.movies.take(3)) {
                try {
                  final detailedMovie = await getMovieDetails(movie.imdbID);
                  if (!recentMovies.any((m) => m.imdbID == detailedMovie.imdbID)) {
                    recentMovies.add(detailedMovie);
                  }
                } catch (e) {
                  continue;
                }
              }
            }
          }
        } catch (e) {
          continue;
        }
      }
      
      return recentMovies.take(15).toList();
    } catch (e) {
      throw Exception('Error getting recent movies: $e');
    }
  }

  Future<List<Movie>> getTrendingMovies() async {
    try {
      final List<Movie> trendingMovies = [];
      
      for (String movieId in _trendingMovieIds) {
        try {
          final movie = await getMovieDetails(movieId);
          trendingMovies.add(movie);
        } catch (e) {
          // Continue with other movies if one fails
          continue;
        }
      }
      
      return trendingMovies;
    } catch (e) {
      throw Exception('Error getting trending movies: $e');
    }
  }

  Future<List<Movie>> getMoviesByGenre(String genre) async {
    try {
      // Search for movies by genre (limited by OMDb API capabilities)
      final queries = _getGenreQueries(genre);
      final List<Movie> movies = [];
      
      for (String query in queries) {
        try {
          final searchResult = await searchMovies(query);
          
          // Get detailed information for each movie
          for (Movie movie in searchResult.movies.take(5)) {
            try {
              final detailedMovie = await getMovieDetails(movie.imdbID);
              if (!movies.any((m) => m.imdbID == detailedMovie.imdbID)) {
                movies.add(detailedMovie);
              }
            } catch (e) {
              continue;
            }
          }
        } catch (e) {
          continue;
        }
      }
      
      return movies.take(20).toList(); // Limit to 20 movies
    } catch (e) {
      throw Exception('Error getting movies by genre: $e');
    }
  }

  Future<List<Movie>> searchMoviesDetailed(String query, {int page = 1}) async {
    try {
      final searchResult = await searchMovies(query, page: page);
      List<Movie> detailedMovies = [];
      
      // Get detailed information for each movie in search results
      for (Movie movie in searchResult.movies.take(10)) {
        try {
          final detailedMovie = await getMovieDetails(movie.imdbID);
          detailedMovies.add(detailedMovie);
        } catch (e) {
          // If detailed fetch fails, add the basic movie info
          detailedMovies.add(movie);
        }
      }
      
      return detailedMovies;
    } catch (e) {
      throw Exception('Error searching movies with details: $e');
    }
  }

  Future<List<Movie>> getMoviesByActor(String actorName) async {
    try {
      final url = Uri.parse('$_baseUrl?apikey=$_apiKey&s=$actorName&type=movie');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Response'] == 'True') {
          final searchResponse = SearchResponse.fromJson(data);
          List<Movie> actorMovies = [];
          
          for (Movie movie in searchResponse.movies.take(10)) {
            try {
              final detailedMovie = await getMovieDetails(movie.imdbID);
              // Check if the actor is actually in this movie
              if (detailedMovie.actors != null && 
                  detailedMovie.actors!.toLowerCase().contains(actorName.toLowerCase())) {
                actorMovies.add(detailedMovie);
              }
            } catch (e) {
              continue;
            }
          }
          
          return actorMovies;
        } else {
          return [];
        }
      } else {
        throw Exception('Failed to get movies by actor');
      }
    } catch (e) {
      throw Exception('Error getting movies by actor: $e');
    }
  }

  Future<List<Movie>> getMoviesByDirector(String directorName) async {
    try {
      final url = Uri.parse('$_baseUrl?apikey=$_apiKey&s=$directorName&type=movie');
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Response'] == 'True') {
          final searchResponse = SearchResponse.fromJson(data);
          List<Movie> directorMovies = [];
          
          for (Movie movie in searchResponse.movies.take(10)) {
            try {
              final detailedMovie = await getMovieDetails(movie.imdbID);
              // Check if the director actually directed this movie
              if (detailedMovie.director != null && 
                  detailedMovie.director!.toLowerCase().contains(directorName.toLowerCase())) {
                directorMovies.add(detailedMovie);
              }
            } catch (e) {
              continue;
            }
          }
          
          return directorMovies;
        } else {
          return [];
        }
      } else {
        throw Exception('Failed to get movies by director');
      }
    } catch (e) {
      throw Exception('Error getting movies by director: $e');
    }
  }

  List<String> _getGenreQueries(String genre) {
    switch (genre.toLowerCase()) {
      case 'action':
        return ['action', 'marvel', 'batman', 'avengers', 'mission', 'fast', 'furious', 'transformers'];
      case 'comedy':
        return ['comedy', 'funny', 'laugh', 'humor', 'austin powers', 'hangover', 'dumb'];
      case 'drama':
        return ['drama', 'story', 'life', 'family', 'oscar', 'award', 'academy'];
      case 'horror':
        return ['horror', 'scary', 'ghost', 'zombie', 'nightmare', 'conjuring', 'insidious'];
      case 'sci-fi':
        return ['star', 'space', 'future', 'robot', 'alien', 'matrix', 'terminator', 'blade runner'];
      case 'romance':
        return ['love', 'romantic', 'romance', 'heart', 'wedding', 'valentine', 'notebook'];
      case 'thriller':
        return ['thriller', 'suspense', 'mystery', 'crime', 'detective', 'murder', 'conspiracy'];
      case 'fantasy':
        return ['fantasy', 'magic', 'wizard', 'lord', 'rings', 'harry potter', 'dragon'];
      case 'adventure':
        return ['adventure', 'quest', 'journey', 'expedition', 'treasure', 'indiana jones'];
      case 'animation':
        return ['animation', 'pixar', 'disney', 'toy story', 'frozen', 'finding'];
      case 'war':
        return ['war', 'battle', 'soldier', 'military', 'world war', 'vietnam', 'saving'];
      case 'western':
        return ['western', 'cowboy', 'wild west', 'gunfight', 'frontier', 'django'];
      case 'crime':
        return ['crime', 'mafia', 'gangster', 'heist', 'robbery', 'godfather', 'scarface'];
      case 'documentary':
        return ['documentary', 'true story', 'real', 'based on', 'biography'];
      case 'musical':
        return ['musical', 'music', 'song', 'dance', 'broadway', 'chicago', 'mamma mia'];
      case 'sport':
        return ['sport', 'football', 'basketball', 'boxing', 'rocky', 'coach', 'team'];
      default:
        return [genre];
    }
  }

  // Utility method to get movie poster in different sizes
  String getMoviePoster(String posterUrl, {String size = 'SX300'}) {
    if (posterUrl == 'N/A' || posterUrl.isEmpty) {
      return '';
    }
    
    // OMDb provides posters in different sizes
    // Available sizes: SX300 (300px), SX150 (150px), SX75 (75px)
    return posterUrl.replaceAll('SX300', size);
  }

  // Utility method to format movie runtime
  String formatRuntime(String? runtime) {
    if (runtime == null || runtime == 'N/A') {
      return 'Runtime unknown';
    }
    
    final minutes = int.tryParse(runtime.replaceAll(' min', ''));
    if (minutes == null) return runtime;
    
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${remainingMinutes}m';
    } else {
      return '${minutes}m';
    }
  }

  // Utility method to get rating color based on score
  String getRatingColor(String? rating) {
    if (rating == null || rating == 'N/A') return 'gray';
    
    final score = double.tryParse(rating);
    if (score == null) return 'gray';
    
    if (score >= 8.0) return 'green';
    if (score >= 7.0) return 'lightgreen';
    if (score >= 6.0) return 'yellow';
    if (score >= 5.0) return 'orange';
    return 'red';
  }

  // Utility method to parse genres into a list
  List<String> parseGenres(String? genres) {
    if (genres == null || genres == 'N/A') return [];
    return genres.split(',').map((genre) => genre.trim()).toList();
  }

  // Utility method to parse cast into a list
  List<String> parseCast(String? actors) {
    if (actors == null || actors == 'N/A') return [];
    return actors.split(',').map((actor) => actor.trim()).toList();
  }

  // Utility method to check if movie is recent (within last 5 years)
  bool isRecentMovie(String? year) {
    if (year == null || year == 'N/A') return false;
    
    final movieYear = int.tryParse(year);
    if (movieYear == null) return false;
    
    final currentYear = DateTime.now().year;
    return (currentYear - movieYear) <= 5;
  }

  // Utility method to check if movie is highly rated
  bool isHighlyRated(String? rating) {
    if (rating == null || rating == 'N/A') return false;
    
    final score = double.tryParse(rating);
    if (score == null) return false;
    
    return score >= 7.5;
  }
}