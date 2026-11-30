import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking.dart';


void main () {

  Booking booking = Booking(
    bookingNumber: 1004,
    summary: '2 x Mission Impossible: Rogue Nation',
    total: 16.00,
    date: '01/01/2026 07:53',
  );

  test('New bookings omit database ids and convert to map', () {
    expect(booking.id, isNull);
    expect(booking.toMap(), <String, Object?>{
      'booking_number': 1004,
      'summary': '2 x Mission Impossible: Rogue Nation',
      'total': 16.00,
      'date': '01/01/2026 07:53',
    });
  });

  test('A database map converts back into a booking', () {
    Map<String, Object?> row = <String, Object?>{
      'id': 7,
      'booking_number': 1010,
      'summary': '1 x Backrooms',
      'total': 7.50,
      'date': '01/01/2026 10:20',
    };

    Booking returned = Booking.fromMap(row);
    expect(returned.id, 7);
    expect(returned.bookingNumber, 1010);
    expect(returned.summary, '1 x Backrooms');
    expect(returned.total, 7.50);
    expect(returned.date, '01/01/2026 10:20');
    expect(returned.toMap(), row);
  });


  test('Whole Number SQLite totals become doubles', () {
    Map<String, Object?> row = booking.toMap();
    row['total'] = 6;
    Booking returned = Booking.fromMap(row);
    expect(returned.total, 6.0);
    expect(returned.total, isA<double>());
  });
} 