import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/movie_model.dart';

class DBService {
  static final DBService _instance = DBService._internal();
  factory DBService() => _instance;
  DBService._internal();

  static Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB('movies.db');
    return _db!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE watchlist(
        id INTEGER PRIMARY KEY,
        title TEXT,
        overview TEXT,
        posterPath TEXT,
        rating REAL,
        releaseDate TEXT,
        genres TEXT
      );
    ''');
    await db.execute('''
      CREATE TABLE favorites(
        id INTEGER PRIMARY KEY,
        title TEXT,
        overview TEXT,
        posterPath TEXT,
        rating REAL,
        releaseDate TEXT,
        genres TEXT
      );
    ''');
    await db.execute('''
      CREATE TABLE ratings(
        id INTEGER PRIMARY KEY,
        rating REAL
      );
    ''');
  }

  Future<void> insertMovie(String table, Movie m) async {
    final db = await database;
    await db.insert(table, m.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeMovie(String table, int id) async {
    final db = await database;
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Movie>> getMovies(String table) async {
    final db = await database;
    final rows = await db.query(table);
    return rows.map((r) => Movie.fromMap(r)).toList();
  }

  Future<void> insertRating(int id, double rating) async {
    final db = await database;
    await db.insert('ratings', {'id': id, 'rating': rating},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<double?> getRating(int id) async {
    final db = await database;
    final rows = await db.query('ratings', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return (rows.first['rating'] as num).toDouble();
  }
}
