import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper.internal();
  factory DatabaseHelper() => instance;

  DatabaseHelper.internal();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'song.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return _createDB(db, version);
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    /// PLAYLIST TABLE
    await db.execute('''
      CREATE TABLE playlists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        created_at INTEGER,
        updated_at INTEGER
      )
    ''');

    /// PLAYLIST SONG RELATION
    await db.execute('''
      CREATE TABLE playlist_songs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        playlist_id INTEGER NOT NULL,
        song_id INTEGER NOT NULL,
        created_at INTEGER,
        FOREIGN KEY (playlist_id) 
          REFERENCES playlists(id) 
          ON DELETE CASCADE,
        UNIQUE(playlist_id, song_id)
      )
    ''');

    /// ANALYTICS TABLE
    await db.execute('''
      CREATE TABLE song_statistics (
        song_id INTEGER PRIMARY KEY,
        play_count INTEGER DEFAULT 0,
        total_play_time INTEGER DEFAULT 0,
        last_played INTEGER,
        first_played INTEGER
      )
    ''');
  }
}
