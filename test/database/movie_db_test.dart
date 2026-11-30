import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/movie_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';



void main () {

  setUp(() async {
    sqfliteFfiInit();
    Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: MovieDatabase.instance.createTables,
      ),
    );
    MovieDatabase.instance.setDatabase(database);

  });

  tearDown(() async {
    await MovieDatabase.instance.close();
  });

  Booking buildBooking(int bookingNumber, String summary, double total) {
    return Booking(
      bookingNumber: bookingNumber,
      summary: summary,
      total: total,
      date: '01/01/2026 10:00',

    );
  }

  test('insertBooking stores an booking and returns its id', () async {
    int id = await MovieDatabase.instance.insertBooking(
    buildBooking(1001, '1 x MISSION IMPOSSIBLE: ROGUE NATION', 7.50),
    );
    expect(id, greaterThan(0));

    List<Booking> bookings =
      await MovieDatabase.instance.getAllBookings();
    expect(bookings.length, 1);
    expect(bookings[0].id, id);
    expect(bookings[0].summary, '1 x MISSION IMPOSSIBLE: ROGUE NATION');
    expect(bookings[0].total, 7.50);
  });

  test('getNextBookingNumber increments the current maximum', () async {
    expect(await MovieDatabase.instance.getNextBookingNumber(), 1001);

    await MovieDatabase.instance.insertBooking(
      buildBooking(1005, 'Order', 5.0),
    );

    expect(await MovieDatabase.instance.getNextBookingNumber(), 1006);
  });


  test('getAllBookings returns newest booking number first', () async {
    await MovieDatabase.instance.insertBooking(
      buildBooking(1001, 'First', 5.0),
    );
    await MovieDatabase.instance.insertBooking(
      buildBooking(1003, 'Third', 9.0),
    );

    await MovieDatabase.instance.insertBooking(
      buildBooking(1002, 'Second', 7.0),
    );

    List<Booking> bookings = await MovieDatabase.instance.getAllBookings();
    expect(bookings[0].bookingNumber, 1003);
    expect(bookings[1].bookingNumber, 1002);
    expect(bookings[2].bookingNumber, 1001);
  });
}
