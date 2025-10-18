import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';

class FavoritesService {
  static const String _favoritesKey = 'favorite_movies';
  
  Future<List<Movie>> getFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritesJson = prefs.getStringList(_favoritesKey) ?? [];
      
      return favoritesJson
          .map((jsonString) => Movie.fromJson(json.decode(jsonString)))
          .toList();
    } catch (e) {
      return [];
    }
  }
  
  Future<bool> addToFavorites(Movie movie) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favorites = await getFavorites();
      
      // Check if movie is already in favorites
      if (favorites.any((fav) => fav.imdbID == movie.imdbID)) {
        return false; // Already in favorites
      }
      
      favorites.add(movie);
      final favoritesJson = favorites
          .map((movie) => json.encode(movie.toJson()))
          .toList();
      
      await prefs.setStringList(_favoritesKey, favoritesJson);
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> removeFromFavorites(String imdbId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favorites = await getFavorites();
      
      favorites.removeWhere((movie) => movie.imdbID == imdbId);
      
      final favoritesJson = favorites
          .map((movie) => json.encode(movie.toJson()))
          .toList();
      
      await prefs.setStringList(_favoritesKey, favoritesJson);
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> isFavorite(String imdbId) async {
    final favorites = await getFavorites();
    return favorites.any((movie) => movie.imdbID == imdbId);
  }
  
  Future<void> clearFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_favoritesKey);
  }
}