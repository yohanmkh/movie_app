import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../screens/movie_card.dart';
import 'details_screen.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      body: Consumer<MovieProvider>(
        builder: (_, prov, __) {
          final list = prov.watchlist;
          if (list.isEmpty) return const Center(child: Text('No movies in watchlist'));
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final m = list[i];
              return MovieCard(
                movie: m,
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => prov.removeFromWatchlist(m.id),
                ),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(movieId: m.id))),
              );
            },
          );
        },
      ),
    );
  }
}
