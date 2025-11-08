import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/movie_model.dart';

class ApiService {
  final String _base = 'https://api.themoviedb.org/3';
  final String _key = dotenv.env['TMDB_API_KEY'] ?? '';

  Future<List<Movie>> fetchMovies(String endpoint) async {
    final url = Uri.parse('$_base/movie/$endpoint?api_key=$_key&language=en-US&page=1');
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('API error: ${res.statusCode}');
    final data = jsonDecode(res.body);
    final List results = data['results'] ?? [];
    return results.map((m) => Movie.fromJson(m)).toList();
  }

  Future<Movie> getMovieDetails(int id) async {
    final url = Uri.parse('$_base/movie/$id?api_key=$_key&append_to_response=credits');
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('API error: ${res.statusCode}');
    return Movie.fromJson(jsonDecode(res.body));
  }

  Future<List<Movie>> searchMovies(String query) async {
    final url = Uri.parse('$_base/search/movie?api_key=$_key&query=${Uri.encodeComponent(query)}');
    final res = await http.get(url);
    if (res.statusCode != 200) throw Exception('API error: ${res.statusCode}');
    final List results = jsonDecode(res.body)['results'] ?? [];
    return results.map((m) => Movie.fromJson(m)).toList();
  }
}
