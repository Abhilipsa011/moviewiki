class Rating {
  final String source;
  final String value;

  Rating({
    required this.source,
    required this.value,
  });

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      source: json['Source'] ?? '',
      value: json['Value'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Source': source,
      'Value': value,
    };
  }
}

class Movie {
  final String title;
  final String year;
  final String imdbID;
  final String type;
  final String poster;
  final String? plot;
  final String? director;
  final String? actors;
  final String? genre;
  final String? runtime;
  final String? imdbRating;
  final String? released;
  final String? rated;
  final String? writer;
  final String? language;
  final String? country;
  final String? awards;
  final String? boxOffice;
  final String? metascore;
  final String? imdbVotes;
  final String? production;
  final String? website;
  final String? dvd;
  final String? totalSeasons;
  final List<Rating>? ratings;
  final String? response;

  Movie({
    required this.title,
    required this.year,
    required this.imdbID,
    required this.type,
    required this.poster,
    this.plot,
    this.director,
    this.actors,
    this.genre,
    this.runtime,
    this.imdbRating,
    this.released,
    this.rated,
    this.writer,
    this.language,
    this.country,
    this.awards,
    this.boxOffice,
    this.metascore,
    this.imdbVotes,
    this.production,
    this.website,
    this.dvd,
    this.totalSeasons,
    this.ratings,
    this.response,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    List<Rating>? ratingsList;
    if (json['Ratings'] != null) {
      ratingsList = (json['Ratings'] as List)
          .map((rating) => Rating.fromJson(rating))
          .toList();
    }

    return Movie(
      title: json['Title'] ?? '',
      year: json['Year'] ?? '',
      imdbID: json['imdbID'] ?? '',
      type: json['Type'] ?? '',
      poster: json['Poster'] ?? '',
      plot: json['Plot'],
      director: json['Director'],
      actors: json['Actors'],
      genre: json['Genre'],
      runtime: json['Runtime'],
      imdbRating: json['imdbRating'],
      released: json['Released'],
      rated: json['Rated'],
      writer: json['Writer'],
      language: json['Language'],
      country: json['Country'],
      awards: json['Awards'],
      boxOffice: json['BoxOffice'],
      metascore: json['Metascore'],
      imdbVotes: json['imdbVotes'],
      production: json['Production'],
      website: json['Website'],
      dvd: json['DVD'],
      totalSeasons: json['totalSeasons'],
      ratings: ratingsList,
      response: json['Response'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Title': title,
      'Year': year,
      'imdbID': imdbID,
      'Type': type,
      'Poster': poster,
      'Plot': plot,
      'Director': director,
      'Actors': actors,
      'Genre': genre,
      'Runtime': runtime,
      'imdbRating': imdbRating,
      'Released': released,
      'Rated': rated,
      'Writer': writer,
      'Language': language,
      'Country': country,
      'Awards': awards,
      'BoxOffice': boxOffice,
      'Metascore': metascore,
      'imdbVotes': imdbVotes,
      'Production': production,
      'Website': website,
      'DVD': dvd,
      'totalSeasons': totalSeasons,
      'Ratings': ratings?.map((rating) => rating.toJson()).toList(),
      'Response': response,
    };
  }
}

class SearchResponse {
  final List<Movie> movies;
  final String totalResults;
  final bool response;

  SearchResponse({
    required this.movies,
    required this.totalResults,
    required this.response,
  });

  factory SearchResponse.fromJson(Map<String, dynamic> json) {
    final searchList = json['Search'] as List<dynamic>?;
    final movies = searchList?.map((movie) => Movie.fromJson(movie)).toList() ?? [];
    
    return SearchResponse(
      movies: movies,
      totalResults: json['totalResults'] ?? '0',
      response: json['Response'] == 'True',
    );
  }
}