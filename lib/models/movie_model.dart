class Movie {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final double rating;
  final String releaseDate;
  final String genres; // comma-separated

  Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.rating,
    required this.releaseDate,
    required this.genres,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    // genres may be list of ids on some endpoints; keep simple for now
    String genres = '';
    if (json['genre_ids'] != null) genres = (json['genre_ids'] as List).join(',');
    if (json['genres'] != null) {
      // details endpoint may return objects
      genres = (json['genres'] as List).map((g) => g['name']).join(',');
    }
    return Movie(
      id: json['id'],
      title: json['title'] ?? '',
      overview: json['overview'] ?? '',
      posterPath: json['poster_path'] ?? '',
      rating: (json['vote_average'] ?? 0).toDouble(),
      releaseDate: json['release_date'] ?? '',
      genres: genres,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'overview': overview,
        'posterPath': posterPath,
        'rating': rating,
        'releaseDate': releaseDate,
        'genres': genres,
      };

  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'] as int,
      title: map['title'] as String,
      overview: map['overview'] as String,
      posterPath: map['posterPath'] as String,
      rating: (map['rating'] as num).toDouble(),
      releaseDate: map['releaseDate'] as String,
      genres: map['genres'] as String,
    );
  }
}
