import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../models/movie_model.dart';
import '../screens/movie_card.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final prov = Provider.of<MovieProvider>(context, listen: false);
    prov.initAll();
  }

  void _onNavBarTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _searchQuery = ''; // Clear search when switching tabs
    });
  }

  List<Movie> _filterMovies(List<Movie> movies) {
    if (_searchQuery.isEmpty) return movies;
    return movies
        .where((movie) =>
            movie.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            movie.overview.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            movie.genres.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _selectedIndex == 0
            ? const Text('Recent Movies')
            : _selectedIndex == 1
                ? const Text('Top Rated Movies')
                : _selectedIndex == 2
                    ? const Text('My Watchlist')
                    : const Text('My Favorites'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Enhanced Search Bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search by title, genre, or keywords...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
            ),
          ),
          Expanded(
            child: _getBody(),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavBarTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Recent',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Top Rated',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'Watchlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }

  Widget _getBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildRecentMoviesView();
      case 1:
        return _buildTopRatedView();
      case 2:
        return _buildWatchlistView();
      case 3:
        return _buildFavoritesView();
      default:
        return _buildRecentMoviesView();
    }
  }

  Widget _buildRecentMoviesView() {
    return Consumer<MovieProvider>(
      builder: (context, prov, _) {
        final list = _filterMovies(prov.recent);
        if (prov.recent.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
            ),
          );
        }
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 80, color: Colors.grey[700]),
                const SizedBox(height: 16),
                Text(
                  'No movies found',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try a different search',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (ctx, i) {
            final m = list[i];
            return MovieCard(
              movie: m,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(movieId: m.id))),
            );
          },
        );
      },
    );
  }

  Widget _buildTopRatedView() {
    return Consumer<MovieProvider>(
      builder: (context, prov, _) {
        final list = _filterMovies(prov.topRated);
        if (prov.topRated.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
            ),
          );
        }
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 80, color: Colors.grey[700]),
                const SizedBox(height: 16),
                Text(
                  'No movies found',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try a different search',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (ctx, i) {
            final m = list[i];
            return MovieCard(
              movie: m,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(movieId: m.id))),
            );
          },
        );
      },
    );
  }

  Widget _buildWatchlistView() {
    return Consumer<MovieProvider>(
      builder: (context, prov, _) {
        final list = _filterMovies(prov.watchlist);
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bookmark_border, size: 100, color: Colors.grey[700]),
                const SizedBox(height: 16),
                Text(
                  prov.watchlist.isEmpty ? 'Your watchlist is empty' : 'No movies found',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  prov.watchlist.isEmpty
                      ? 'Add movies to watch later'
                      : 'Try a different search',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (ctx, i) {
            final m = list[i];
            return MovieCard(
              movie: m,
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                color: Colors.grey,
                onPressed: () => prov.removeFromWatchlist(m.id),
              ),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(movieId: m.id))),
            );
          },
        );
      },
    );
  }

  Widget _buildFavoritesView() {
    return Consumer<MovieProvider>(
      builder: (context, prov, _) {
        final list = _filterMovies(prov.favorites);
        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border, size: 100, color: Colors.grey[700]),
                const SizedBox(height: 16),
                Text(
                  prov.favorites.isEmpty ? 'Your favorites list is empty' : 'No movies found',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  prov.favorites.isEmpty
                      ? 'Add your favorite movies here'
                      : 'Try a different search',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            ),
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
                    const SnackBar(
                      content: Text('Removed from favorites'),
                      backgroundColor: Colors.red,
                    ),
                  );
                },
              ),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(movieId: m.id))),
            );
          },
        );
      },
    );
  }
}
