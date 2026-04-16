import 'package:flutter/material.dart';
import '../models/tour.dart';
import '../services/api_service.dart';

class BookingScreen extends StatefulWidget {
  final Tour tour;
  const BookingScreen({super.key, required this.tour});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final ApiService _api = ApiService();
  int _numberOfPeople = 1;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final total = widget.tour.price * _numberOfPeople;
    return Scaffold(
      appBar: AppBar(title: const Text('Бронирование'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.tour.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                        '${widget.tour.destination} | ${widget.tour.durationDays} дн'),
                    Text(
                        '${widget.tour.price.toStringAsFixed(0)} ₽ за человека'),
                    Text('Доступно мест: ${widget.tour.availableSlots}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Количество человек:', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: _numberOfPeople > 1
                      ? () => setState(() => _numberOfPeople--)
                      : null,
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('$_numberOfPeople',
                      style: const TextStyle(fontSize: 18)),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _numberOfPeople < widget.tour.availableSlots
                      ? () => setState(() => _numberOfPeople++)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Общая стоимость:',
                      style: TextStyle(fontSize: 16)),
                  Text(
                    '${total.toStringAsFixed(0)} ₽',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading
                    ? null
                    : () async {
                        setState(() => _loading = true);
                        final response = await _api.createBooking(
                            widget.tour.id, _numberOfPeople);
                        setState(() => _loading = false);
                        if (response.success && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Бронирование успешно!')),
                          );
                          Navigator.pop(context);
                        } else if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    response.error ?? 'Ошибка бронирования')),
                          );
                        }
                      },
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Подтвердить бронирование'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
