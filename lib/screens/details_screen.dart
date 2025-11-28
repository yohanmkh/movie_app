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
  String? error;
  final api = ApiService();
  double? userRating;
  bool isInWatchlist = false;
  bool isInFavorites = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      movie = await api.getMovieDetails(widget.movieId);
      final prov = Provider.of<MovieProvider>(context, listen: false);
      userRating = await prov.getLocalRating(widget.movieId);
      isInWatchlist = prov.watchlist.any((m) => m.id == widget.movieId);
      isInFavorites = prov.favorites.any((m) => m.id == widget.movieId);
      setState(() { loading = false; });
    } catch (e) {
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  void _showRatingDialog() {
    double tempRating = userRating ?? 5.0;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Rate this Movie'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tempRating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final starValue = (i + 1) * 2.0;
                  return IconButton(
                    icon: Icon(
                      tempRating >= starValue ? Icons.star : 
                      tempRating >= starValue - 1 ? Icons.star_half : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                    onPressed: () => setDialogState(() => tempRating = starValue),
                  );
                }),
              ),
              Slider(
                value: tempRating,
                min: 0,
                max: 10,
                divisions: 20,
                label: tempRating.toStringAsFixed(1),
                onChanged: (v) => setDialogState(() => tempRating = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final prov = Provider.of<MovieProvider>(context, listen: false);
                await prov.rateLocally(widget.movieId, tempRating);
                setState(() => userRating = tempRating);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Rated ${tempRating.toStringAsFixed(1)}/10')),
                );
              },
              child: const Text('Save Rating'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<MovieProvider>(context);
    
    // Update status from provider
    isInWatchlist = prov.watchlist.any((m) => m.id == widget.movieId);
    isInFavorites = prov.favorites.any((m) => m.id == widget.movieId);

    return Scaffold(
      appBar: AppBar(
        title: Text(movie?.title ?? 'Movie Details'),
        actions: [
          if (movie != null) ...[
            IconButton(
              icon: Icon(
                isInFavorites ? Icons.favorite : Icons.favorite_border,
                color: isInFavorites ? Colors.red : null,
              ),
              onPressed: () async {
                if (isInFavorites) {
                  await prov.removeFromFavorites(movie!.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Removed from favorites')),
                  );
                } else {
                  await prov.addToFavorites(movie!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Added to favorites')),
                  );
                }
              },
            ),
            IconButton(
              icon: Icon(
                isInWatchlist ? Icons.bookmark : Icons.bookmark_border,
                color: isInWatchlist ? Colors.blue : null,
              ),
              onPressed: () async {
                if (isInWatchlist) {
                  await prov.removeFromWatchlist(movie!.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Removed from watchlist')),
                  );
                } else {
                  await prov.addToWatchlist(movie!);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Added to watchlist')),
                  );
                }
              },
            ),
          ],
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error: $error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            loading = true;
                            error = null;
                          });
                          _load();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Poster
                      if (movie!.posterPath.isNotEmpty)
                        Stack(
                          children: [
                            Image.network(
                              'https://image.tmdb.org/t/p/w500${movie!.posterPath}',
                              width: double.infinity,
                              height: 400,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 100,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Theme.of(context).scaffoldBackgroundColor,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            Text(
                              movie!.title,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            
                            // Release date and genres
                            Row(
                              children: [
                                if (movie!.releaseDate.isNotEmpty) ...[
                                  const Icon(Icons.calendar_today, size: 16),
                                  const SizedBox(width: 4),
                                  Text(movie!.releaseDate),
                                  const SizedBox(width: 16),
                                ],
                                const Icon(Icons.star, size: 16, color: Colors.amber),
                                const SizedBox(width: 4),
                                Text('${movie!.rating.toStringAsFixed(1)}/10'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            
                            // Genres
                            if (movie!.genres.isNotEmpty)
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: movie!.genres.split(',').map((genre) {
                                  return Chip(
                                    label: Text(genre.trim(), style: const TextStyle(fontSize: 12)),
                                    padding: EdgeInsets.zero,
                                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  );
                                }).toList(),
                              ),
                            const SizedBox(height: 16),
                            
                            // User rating section
                            Card(
                              child: InkWell(
                                onTap: _showRatingDialog,
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.star_rate, size: 32, color: Colors.amber),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text('Your Rating', style: TextStyle(fontWeight: FontWeight.bold)),
                                            Text(
                                              userRating != null 
                                                  ? '${userRating!.toStringAsFixed(1)}/10' 
                                                  : 'Tap to rate this movie',
                                              style: TextStyle(
                                                color: userRating != null ? Colors.amber : Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(Icons.chevron_right),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            
                            // Overview
                            Text(
                              'Overview',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              movie!.overview.isNotEmpty 
                                  ? movie!.overview 
                                  : 'No overview available.',
                              style: const TextStyle(height: 1.5),
                            ),
                            const SizedBox(height: 24),
                            
                            // Action buttons
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      if (isInWatchlist) {
                                        await prov.removeFromWatchlist(movie!.id);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Removed from watchlist')),
                                        );
                                      } else {
                                        await prov.addToWatchlist(movie!);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Added to watchlist')),
                                        );
                                      }
                                    },
                                    icon: Icon(isInWatchlist ? Icons.bookmark : Icons.bookmark_border),
                                    label: Text(isInWatchlist ? 'In Watchlist' : 'Add to Watchlist'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isInWatchlist ? Colors.blue : null,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      if (isInFavorites) {
                                        await prov.removeFromFavorites(movie!.id);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Removed from favorites')),
                                        );
                                      } else {
                                        await prov.addToFavorites(movie!);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Added to favorites')),
                                        );
                                      }
                                    },
                                    icon: Icon(isInFavorites ? Icons.favorite : Icons.favorite_border),
                                    label: Text(isInFavorites ? 'Favorited' : 'Add to Favorites'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isInFavorites ? Colors.red : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
