import 'package:flutter/material.dart';
import '../models/tour.dart';
import '../services/api_service.dart';

class BookingScreen extends StatefulWidget {
  final Tour tour;
  BookingScreen({required this.tour});

  @override
  _BookingScreenState createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final ApiService _api = ApiService();
  int _numberOfPeople = 1;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final total = widget.tour.price * _numberOfPeople;
    return Scaffold(
      appBar: AppBar(title: Text('Бронирование')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.tour.name, style: TextStyle(fontSize: 22)),
            SizedBox(height: 16),
            Text('Количество человек:'),
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.remove),
                  onPressed: _numberOfPeople > 1
                      ? () => setState(() => _numberOfPeople--)
                      : null,
                ),
                Text('$_numberOfPeople', style: TextStyle(fontSize: 20)),
                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: _numberOfPeople < widget.tour.availableSlots
                      ? () => setState(() => _numberOfPeople++)
                      : null,
                ),
              ],
            ),
            SizedBox(height: 16),
            Text('Общая стоимость: ${total.toStringAsFixed(0)} ₽'),
            SizedBox(height: 24),
            _loading
                ? Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: () async {
                      setState(() => _loading = true);
                      final response = await _api.createBooking(
                          widget.tour.id, _numberOfPeople);
                      setState(() => _loading = false);
                      if (response.success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Бронирование успешно!')));
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(response.error ?? 'Ошибка')));
                      }
                    },
                    child: Text('Подтвердить'),
                  ),
          ],
        ),
      ),
    );
  }
}
