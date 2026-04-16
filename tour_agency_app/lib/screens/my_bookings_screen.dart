import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/booking.dart';
import '../widgets/booking_card.dart';
import '../widgets/loading_indicator.dart';

class MyBookingsScreen extends StatefulWidget {
  @override
  _MyBookingsScreenState createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final ApiService _api = ApiService();
  List<Booking> _bookings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _loading = true);
    final res = await _api.getMyBookings();
    if (res.success && res.data != null) {
      setState(() {
        _bookings = res.data!;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка загрузки')));
    }
  }

  Future<void> _cancelBooking(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Отменить бронирование?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false), child: Text('Нет')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true), child: Text('Да')),
        ],
      ),
    );
    if (confirm != true) return;
    final res = await _api.cancelBooking(id);
    if (res.success) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Бронирование отменено')));
      _loadBookings();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(res.error ?? 'Ошибка')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Мои бронирования')),
      body: _loading
          ? LoadingIndicator()
          : _bookings.isEmpty
              ? Center(child: Text('У вас пока нет бронирований'))
              : ListView.builder(
                  itemCount: _bookings.length,
                  itemBuilder: (ctx, i) => BookingCard(
                    booking: _bookings[i],
                    onCancel: _bookings[i].status != 'cancelled'
                        ? () => _cancelBooking(_bookings[i].id)
                        : null,
                  ),
                ),
    );
  }
}
