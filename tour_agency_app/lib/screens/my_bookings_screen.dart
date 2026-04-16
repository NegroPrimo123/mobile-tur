import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/booking.dart';
import '../widgets/booking_card.dart';
import '../widgets/loading_indicator.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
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
    if (res.success && res.data != null && mounted) {
      setState(() {
        _bookings = res.data!;
        _loading = false;
      });
    } else if (mounted) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка загрузки бронирований')),
      );
    }
  }

  Future<void> _cancelBooking(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Отменить бронирование?'),
        content: const Text('Это действие нельзя отменить.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Нет')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Да')),
        ],
      ),
    );
    if (confirm != true) return;
    final res = await _api.cancelBooking(id);
    if (res.success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Бронирование отменено')),
      );
      _loadBookings();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.error ?? 'Ошибка отмены')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мои бронирования'), centerTitle: true),
      body: _loading
          ? const LoadingIndicator()
          : _bookings.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bookmark_border,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text('У вас пока нет бронирований',
                          style: TextStyle(color: Colors.grey.shade600)),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/tours'),
                        child: const Text('Посмотреть туры'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadBookings,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _bookings.length,
                    itemBuilder: (ctx, i) => BookingCard(
                      booking: _bookings[i],
                      onCancel: _bookings[i].status != 'cancelled'
                          ? () => _cancelBooking(_bookings[i].id)
                          : null,
                    ),
                  ),
                ),
    );
  }
}
