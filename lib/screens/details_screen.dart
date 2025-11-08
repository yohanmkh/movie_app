import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/movie_model.dart';
import '../providers/movie_provider.dart';

class DetailsScreen extends StatefulWidget {
  final int movieId;
  const DetailsScreen({Key? key, required this.movieId}) : super(key: key);
  @override State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  Movie? movie;
  bool loading = true;
  final api = ApiService();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    movie = await api.getMovieDetails(widget.movieId);
    setState(() { loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<MovieProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: Text(movie?.title ?? 'Details')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (movie!.posterPath.isNotEmpty)
                    Image.network('https://image.tmdb.org/t/p/w500${movie!.posterPath}'),
                  const SizedBox(height: 8),
                  Text(movie!.title, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(movie!.overview),
                  const SizedBox(height: 16),
                  Row(children: [
                    ElevatedButton(
                      onPressed: () async {
                        await prov.addToWatchlist(movie!);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to watchlist')));
                      },
                      child: const Text('Add to Watchlist'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        await prov.addToFavorites(movie!);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to favorites')));
                      },
                      child: const Text('Add to Favorites'),
                    ),
                  ]),
                ],
              ),
            ),
    );
  }
}
