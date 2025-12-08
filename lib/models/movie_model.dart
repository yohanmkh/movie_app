class Movie {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final double rating;
  final String releaseDate;
  final String genres; // comma-separated

  // TMDB Genre ID to Name mapping
  static const Map<int, String> genreMap = {
    28: 'Action',
    12: 'Adventure',
    16: 'Animation',
    35: 'Comedy',
    80: 'Crime',
    99: 'Documentary',
    18: 'Drama',
    10751: 'Family',
    14: 'Fantasy',
    36: 'History',
    27: 'Horror',
    10402: 'Music',
    9648: 'Mystery',
    10749: 'Romance',
    878: 'Science Fiction',
    10770: 'TV Movie',
    53: 'Thriller',
    10752: 'War',
    37: 'Western',
  };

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
    String genres = '';
    
    // Handle genre_ids (from list endpoints)
    if (json['genre_ids'] != null) {
      final genreIds = json['genre_ids'] as List;
      genres = genreIds
          .map((id) => genreMap[id] ?? 'Unknown')
          .where((name) => name != 'Unknown')
          .join(', ');
    }
    
    // Handle genres (from details endpoint)
    if (json['genres'] != null) {
      genres = (json['genres'] as List).map((g) => g['name']).join(', ');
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
