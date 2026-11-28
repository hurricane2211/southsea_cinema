class Booking {
  int? id;
  int bookingNumber;
  String summary;
  double total;
  String date;


  Booking({
    this.id,
    required this.bookingNumber,
    required this.summary,
    required this.total,
    required this.date,
  });


  Map<String, Object?> toMap() {

    Map<String, Object?> data = <String, Object?>{
    'booking_number': bookingNumber,
    'summary': summary,
    'total': total,
    'date': date,
  };

  if (id != null) {
    data['id'] = id;
  }
  return data;

  }

  factory Booking.fromMap(Map<String, Object?> map) {
    int bookingNumber = map['booking_number'] as int;
    String summary = map['summary'] as String;
    num totalNumber = num.parse(map['total'] as String);
    double total = totalNumber.toDouble();
    String date = map['date'] as String;

    return Booking (
      id: map['id'] as int?,
      bookingNumber: bookingNumber,
      summary: summary,
      total: total,
      date: date,
    );

  }


  





}