import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../screens/movie_card.dart';
import 'details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<MovieProvider>(
        builder: (context, prov, _) {
          final list = prov.favorites;
          if (list.isEmpty) {
            return const Center(
              child: Text('Your favorites list is empty'),
            );
          }
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (ctx, i) {
              final m = list[i];
              return MovieCard(
                movie: m,
                trailing: IconButton(
                  icon: const Icon(Icons.favorite),
                  color: Colors.red,
                  onPressed: () async {
                    await prov.removeFromFavorites(m.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Removed from favorites')),
                    );
                  },
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailsScreen(movieId: m.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
