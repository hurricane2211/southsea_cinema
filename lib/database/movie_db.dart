import 'package:path/path.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:sqflite/sqflite.dart';

class MovieDatabase {

  MovieDatabase._internal();

  static final MovieDatabase instance = MovieDatabase._internal();

  static Database? _database;


  void setDatabase(Database? db) {
    _database = db;
  }

  Future<Database> get database async {
    Database? cachedDatabase = _database;
    if (cachedDatabase !=null) {
      return cachedDatabase;
    }

    Database db = await _initDB('movie_data.db');
    _database = db;
    return db;  
    }

    Future<Database> _initDB(String fileName) async {
      String folder = await getDatabasesPath();
      String filePath = join(folder, fileName);
      Database db = await openDatabase(
        filePath,
        version: 1,
        onCreate: _createDB,
      );
      return db;
    }

    Future<void> _createDB(Database db, int version) async {
      await createTables(db, version);

      await db.insert('bookings', <String, Object?>{
        'booking_number': 1003,
        'summary': '1 x Backrooms',
        'total': 7.50,
        'date': '18/04/2026 12:45',
      });

      await db.insert('bookings', <String, Object?>{
        'booking_number': 1002,
        'summary': '2 x MISSION IMPOSSIBLE: ROGUE NATION',
        'total': 15.00,
        'date': '12/04/2025 15:32',
      });

      await db.insert('bookings', <String, Object?>{
        'booking_number': 1002,
        'summary': '3 x MISSION IMPOSSIBLE: ROGUE NATION',
        'total': 22.50,
        'date': '16/05/2026, 17:41',
      });
    }


    Future<void> createTables(Database db, int version) async {
      await db.execute('''
          CREATE TABLE IF NOT EXISTS bookings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          booking_number INTEGER NOT NULL,
          summary TEXT NOT NULL,
          total REAL NOT NULL,
          date TEXT NOT NULL
          )''');
    }

    Future<int> insertBooking(Booking booking) async {
      Database db = await database;
      int id = await db.insert('bookings', booking.toMap());
      return id;
    }

    Future<List<Booking>> getAllBookings() async {
      Database db = await database;
      List<Map<String,Object?>> records = await db.query(
        'bookings',
        orderBy: 'booking_number DESC',
      );

      List<Booking> bookings = [];
      for (Map<String, Object?> row in records) {
        bookings.add(Booking.fromMap(row)); 
      }

      return bookings;

    }


    Future<int> getNextBookingNumber() async {
      Database db = await database;
      List<Map<String, Object?>> records = await db.rawQuery(
        'SELECT MAX(booking_number) as max_num FROM bookings',
      );

      if (records.isEmpty) {
        return 1001;
      }

      Object? maxValue = records[0]['max_num'];
      if (maxValue == null) {
        return 1001;
      }

      int currentMax = maxValue as int;
      return currentMax + 1;
    }


    Future<void> close() async {
      Database? cachedDatabase = _database;
      if (cachedDatabase != null) {
        await cachedDatabase.close();
        _database = null;
      }
    }
}


