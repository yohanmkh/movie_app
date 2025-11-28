import 'package:flutter/foundation.dart';
import '../models/movie_model.dart';
import '../services/api_service.dart';
import '../services/db_service.dart';

class MovieProvider extends ChangeNotifier {
  final api = ApiService();
  final db = DBService();

  List<Movie> recent = [];
  List<Movie> topRated = [];
  List<Movie> watchlist = [];
  List<Movie> favorites = [];
  String? error;
  bool isLoading = false;

  Future<void> initAll() async {
    await loadRemote();
    await loadLocal();
  }

  Future<void> loadRemote() async {
    isLoading = true;
    error = null;
    notifyListeners();
    
    try {
      recent = await api.fetchMovies('now_playing');
      topRated = await api.fetchMovies('top_rated');
    } catch (e) {
      error = e.toString();
      debugPrint('Error loading movies: $e');
    }
    
    isLoading = false;
    notifyListeners();
  }

  Future<void> loadLocal() async {
    watchlist = await db.getMovies('watchlist');
    favorites = await db.getMovies('favorites');
    notifyListeners();
  }

  Future<void> addToWatchlist(Movie m) async {
    await db.insertMovie('watchlist', m);
    await loadLocal();
  }

  Future<void> removeFromWatchlist(int id) async {
    await db.removeMovie('watchlist', id);
    await loadLocal();
  }

  Future<void> addToFavorites(Movie m) async {
    await db.insertMovie('favorites', m);
    await loadLocal();
  }

  Future<void> removeFromFavorites(int id) async {
    await db.removeMovie('favorites', id);
    await loadLocal();
  }

  Future<void> rateLocally(int id, double rating) async {
    await db.insertRating(id, rating);
    notifyListeners();
  }

  Future<double?> getLocalRating(int id) => db.getRating(id);
}
