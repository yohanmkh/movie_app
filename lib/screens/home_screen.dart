import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../screens/movie_card.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MovieProvider>(context, listen: false).initAll();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recent Movies'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by title, genre, year...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
            ),
          ),
          Expanded(
            child: Consumer<MovieProvider>(
              builder: (context, prov, _) {
                if (prov.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text('Error: ${prov.error}', textAlign: TextAlign.center),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => prov.loadRemote(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                if (prov.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = prov.recent;
                if (list.isEmpty) {
                  return const Center(child: Text('No movies found'));
                }
                
                // Filter movies based on search query
                final filteredList = _searchQuery.isEmpty
                    ? list
                    : list.where((m) {
                        return m.title.toLowerCase().contains(_searchQuery) ||
                            m.genres.toLowerCase().contains(_searchQuery) ||
                            m.releaseDate.contains(_searchQuery) ||
                            m.overview.toLowerCase().contains(_searchQuery);
                      }).toList();

                if (filteredList.isEmpty) {
                  return const Center(child: Text('No movies match your search'));
                }

                return ListView.builder(
                  itemCount: filteredList.length,
                  itemBuilder: (ctx, i) {
                    final m = filteredList[i];
                    return MovieCard(
                      movie: m,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => DetailsScreen(movieId: m.id)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
