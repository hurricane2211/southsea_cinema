import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/cart_item.dart';
import 'package:southsea_cinema/repositories/cart_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/database/movie_db.dart';

class BasketView extends StatefulWidget {
  const BasketView({super.key});

  @override

  State<BasketView> createState() {
    return _BasketViewState();
  }
}

class _BasketViewState extends State<BasketView> {
  List<Booking> _bookings = [];
  bool _loading = true;
  String _errorMessage = '';

  String _confirmationMessage = '';

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      List<Booking> bookings = await MovieDatabase.instance.getAllBookings();
      if (!mounted) {
        return;
      }
      setState(() {
        _bookings = bookings;
        _loading = false;
      });

    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Could not load orders: $error';
        _loading = false;
      });


    }
  }

  String _buildSummary(List<CartItem> items) {
    List<String> parts = [];
    for (CartItem item in items) {
      parts.add('${item.quantity} x ${item.movie.title}');
    }
    return parts.join(', '); 
  }

  String _formatDate(DateTime now) {
    String day = now.day.toString().padLeft(2, '0');
    String month = now.month.toString().padLeft(2, '0');
    String hour = now.hour.toString().padLeft(2, '0');
    String minute = now.minute.toString().padLeft(2, '0');
    return '$day/$month/${now.year} $hour:$minute';
  }

  Future<void> _checkout(CartRepository cart, List<CartItem> items) async{
    String summary = _buildSummary(items);
    double total = cart.getTotalPrice() + 4.00;
    String date = _formatDate(DateTime.now());

    try {
      MovieDatabase database = MovieDatabase.instance;
      int bookingNumber = await database.getNextBookingNumber();
      Booking booking = Booking(
        bookingNumber: bookingNumber,
        summary: summary,
        total: total,
        date: date,
      );

      await database.insertBooking(booking);
      cart.clear();
      if (!mounted) {
        return;
      }
      setState(() {
        _bookings.insert(0, booking);
        _confirmationMessage = 'Booking $bookingNumber saved';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _confirmationMessage = 'Could not save your order $error';
      });
    }
  }

  Widget _buildBookingCard(Booking booking) {
    return Card(
      color: cinemaSurface,
      margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Booking ${booking.bookingNumber}',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('£${booking.total.toStringAsFixed(2)}'),
              ]
            ),
            SizedBox(height: 4),
            Text(booking.summary),
            SizedBox(height: 4),
            Text(booking.date, style: TextStyle(fontSize: 12, color: cinemaFontWhite))
          ],
        )
      )
    );
  }

  Widget _buildBookingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 15),
        Text('My Orders', style: TextStyle(fontSize: 12, color: cinemaBrand )),
        SizedBox(height: 15),

        if (_loading)
          Center(child: CircularProgressIndicator())

        
        else if (_errorMessage.isNotEmpty)
          Text(_errorMessage, style: TextStyle(fontSize: 12))


        else if (_bookings.isEmpty)
          Text(
            'No Orders Yet...',
            style: TextStyle(fontSize: 10, color: cinemaFontMuted)
          )

        else
          for (Booking booking in _bookings)
            _buildBookingCard(booking)
        
      ]
    );
  }

  Widget _buildEmptyState() {
    return Center(
        child: Padding(
            padding: EdgeInsets.symmetric(vertical: 64.0),
            child: Text('Basket is Empty...',
                style: TextStyle(color: cinemaFontMuted))));
  }

  Widget _buildItem(CartRepository cart, CartItem item, int index) {
    return ColoredBox(
      color: const Color.fromARGB(255, 40, 41, 47),
      child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.movie.title,
                            style: TextStyle(
                                color: cinemaBrand,
                                fontWeight: FontWeight.bold)),
                      ),
                      SizedBox(width: 20),
                      Text('${item.quantity} Ticket(s)',
                          style: TextStyle(color: cinemaFontMuted))
                    ],
                  ),
                  Text('£${item.lineTotal.toStringAsFixed(2)}'),
                ])),
            IconButton(
                icon: Icon(Icons.delete_outline, color: cinemaFontWhite),
                onPressed: () {
                  setState(() {
                    cart.removeItem(index);
                  });
                })
          ])),
    );
  }

  Widget _buildHelperRow(String label, String value, Color color,
      {bool emphasise = true}) {
    TextStyle style;
    if (emphasise) {
      style =
          TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20);
    } else {
      style = TextStyle(color: color, fontSize: 15);
    }

    return Padding(
        padding: EdgeInsets.symmetric(vertical: 4),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(label, style: style), Text(value, style: style)]));
  }

  Widget _buildBasketContents(CartRepository cart, List<CartItem> items) {
    List<Widget> contents = [];

    contents.add(Text('Basket', style: cinemaHeaderStyle));
    contents.add(SizedBox(height: 20));
    contents.add(Text('Items',
        style: TextStyle(
            color: cinemaFontMuted,
            fontSize: 15,
            decoration: TextDecoration.underline)));
    contents.add(SizedBox(height: 20));

    for (int index = 0; index < items.length; index++) {
      contents.add(_buildItem(cart, items[index], index));
      contents.add(SizedBox(height: 10));
    }

    contents.add(SizedBox(height: 20));

    contents
        .add(_buildHelperRow('Service Charge', '£${4.00}', cinemaFontMuted));

    contents.add(_buildHelperRow('Total Due',
        '£${(cart.getTotalPrice() + 4.00).toStringAsFixed(2)}', cinemaFontWhite,
        emphasise: true));

    contents.add(SizedBox(height: 24));

    contents.add(SizedBox(
        width: double.infinity,
        child: PrimaryButton(
            label: 'Checkout',
            onPressed: () {
              _checkout(cart, items);
            })));

    if (_confirmationMessage.isNotEmpty) {
      contents.add(SizedBox(height: 5));
      contents.add(
          Text(_confirmationMessage, style: TextStyle(color: cinemaFontMuted)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: contents,
    );
  }

  @override
  Widget build(BuildContext context) {
    CartRepository cart = CartRepository.instance;
    List<CartItem> items = cart.getContents();

    Widget content;
    if (items.isEmpty) {
      if (_confirmationMessage.isNotEmpty) {
        content = Column(children: [
          _buildEmptyState(),
          Text(_confirmationMessage,
              style: TextStyle(
                  color: cinemaFontMuted, fontWeight: FontWeight.bold)),
          _buildBookingsSection()
        ]);
      } else {
        content = Column(children: [
          _buildEmptyState(),
          _buildBookingsSection(),
          ]);
      }
    } else {
      content = Column(children: [
          _buildBasketContents(cart, items),
          _buildBookingsSection(),
          ]);

    }

    return Scaffold(
        appBar: AppBar(
          title: Text(appTitle, style: cinemaHeaderStyle),
        ),
        drawer: NavDrawer(),
        body: SingleChildScrollView(
            padding: EdgeInsets.all(16.0), child: content));
  }
}
