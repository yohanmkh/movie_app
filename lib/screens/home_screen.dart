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
  @override
  void initState() {
    super.initState();
    final prov = Provider.of<MovieProvider>(context, listen: false);
    prov.initAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recent Movies')),
      body: Consumer<MovieProvider>(
        builder: (context, prov, _) {
          final list = prov.recent;
          if (list.isEmpty) return const Center(child: CircularProgressIndicator());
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
      ),
    );
  }
}
