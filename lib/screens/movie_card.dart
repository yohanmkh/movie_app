import 'package:flutter/material.dart';
import '../models/movie_model.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback? onTap;
  final Widget? trailing;

  const MovieCard({Key? key, required this.movie, this.onTap, this.trailing}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final posterUrl = movie.posterPath.isNotEmpty ? 'https://image.tmdb.org/t/p/w342${movie.posterPath}' : null;
    return ListTile(
      leading: posterUrl != null ? Image.network(posterUrl, width: 50, fit: BoxFit.cover) : null,
      title: Text(movie.title),
      subtitle: Text(movie.releaseDate),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
