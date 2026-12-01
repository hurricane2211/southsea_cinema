import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/movie_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/cart_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/cart_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';


void main (){

  Movie movie = Movie(
          id: 'movie_1',
          title: 'testmovie',
          releaseYear: 2026,
          ageRating: 'PG',
          description: 'This is a test of the Movie Model',
          price: 7.50,
          imagePath: 'assets/images/backrooms2026_poster.png',
          screening: 'Monday 18th Oct 2032 @ 15:00');

  setUp(() async {
    CartRepository.instance.clear();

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


  testWidgets('Checkout saves the booking, clears the basket', (WidgetTester tester) async {
    CartRepository.instance.addItem(
      CartItem(movie: movie, quantity: 2)
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BasketView(),
      ),
    );

    await tester.runAsync(() async{
      await tester.tap(find.text('Checkout'));
      await tester.pumpAndSettle();
    });
    await tester.pumpAndSettle;

    List<Booking>? bookings = await tester.runAsync(() async{
      return await MovieDatabase.instance.getAllBookings();
    });

    expect(bookings, isNotNull);
    if (bookings != null) {
      expect(bookings.length, 1);
      expect(bookings[0].bookingNumber, 1001);
      expect(bookings[0].summary, '2 x testmovie');
      expect(bookings[0].total, 15.00);
    }
    expect(CartRepository.instance.getContents(), isEmpty);
    expect(find.text('Booking 1001'), findsOneWidget);

    
  });

  testWidgets('Checkout keeps the basket when saving fails', (WidgetTester tester) async {
    CartRepository.instance.addItem(
      CartItem(movie: movie, quantity: 2)
    );
    await tester.runAsync(() async {
      Database database = await MovieDatabase.instance.database;
      await database.execute('DROP TABLE bookings');
    });
    await tester.pumpWidget(const MaterialApp(home: BasketView()));
    await tester.runAsync(() async {
      await tester.tap(find.text('Checkout'));
      await tester.pumpAndSettle();
    });
    await tester.pumpAndSettle();

    expect(CartRepository.instance.getContents().length, 1);
    expect(find.text('testmovie'), findsOneWidget);
    expect(find.textContaining('Could not save your order'), findsOneWidget);
  });


  testWidgets('Bookings are listed newest firest', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      await MovieDatabase.instance.insertBooking(
        Booking(
          bookingNumber: 1001,
          summary: '1 x testmovie',
          total: 7.50,
          date: '01/01/2026 10:00',
        ),
      );

      await MovieDatabase.instance.insertBooking(
        Booking(
          bookingNumber: 1002,
          summary: '2 x testmovie',
          total: 15.00,
          date: '02/01/2026 10:00',
        ),
      );

      await tester.pumpWidget(MaterialApp(home: BasketView()));
      await tester.pumpAndSettle();

    });

    await tester.pump();

    expect(find.text('Booking 1001'), findsOneWidget);
    expect(find.text('Booking 1002'), findsOneWidget);
    expect(find.text('1 x testmovie'), findsOneWidget);
    expect(find.text('2 x testmovie'), findsOneWidget);
    double newestY = tester.getTopLeft(find.text('Booking 1002')).dy;
    double oldestY = tester.getTopLeft(find.text('Booking 1001')).dy;
    expect(newestY, lessThan(oldestY));

  });

  testWidgets('Bookings Section displays empty state when no bookings exist', (WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(MaterialApp(home: BasketView()));
      await tester.pumpAndSettle();
    });
    await tester.pump();
    expect(find.text('No Orders Yet...'), findsOneWidget);
  });
}