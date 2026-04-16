import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/tour.dart';
import '../models/review.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/review_card.dart';
import 'booking_screen.dart';

class TourDetailScreen extends StatefulWidget {
  final int tourId;
  const TourDetailScreen({super.key, required this.tourId});

  @override
  State<TourDetailScreen> createState() => _TourDetailScreenState();
}

class _TourDetailScreenState extends State<TourDetailScreen> {
  final ApiService _api = ApiService();
  Tour? _tour;
  List<Review> _reviews = [];
  bool _loading = true;
  bool _isReviewing = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final tourRes = await _api.getTour(widget.tourId);
    final reviewsRes = await _api.getTourReviews(widget.tourId);
    if (tourRes.success && tourRes.data != null && mounted) {
      setState(() => _tour = tourRes.data);
    }
    if (reviewsRes.success && reviewsRes.data != null && mounted) {
      setState(() => _reviews = reviewsRes.data!);
    }
    if (mounted) setState(() => _loading = false);
  }

  void _showReviewDialog() {
    final ratingController = ValueNotifier<int>(5);
    final commentController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Оставить отзыв'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text('Оценка: '),
                ValueListenableBuilder<int>(
                  valueListenable: ratingController,
                  builder: (_, rating, __) {
                    return Row(
                      children: List.generate(
                          5,
                          (i) => IconButton(
                                icon: Icon(
                                    i < rating ? Icons.star : Icons.star_border,
                                    color: Colors.amber),
                                onPressed: () => ratingController.value = i + 1,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              )),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: commentController,
              decoration: const InputDecoration(
                labelText: 'Ваш отзыв',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () async {
              if (commentController.text.trim().isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Введите текст отзыва')),
                );
                return;
              }
              Navigator.pop(ctx);
              setState(() => _isReviewing = true);
              final res = await _api.createReview(
                widget.tourId,
                ratingController.value,
                commentController.text.trim(),
              );
              setState(() => _isReviewing = false);
              if (res.success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Отзыв добавлен')),
                );
                _loadData();
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                          Text(res.error ?? 'Ошибка при добавлении отзыва')),
                );
              }
            },
            child: const Text('Отправить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_tour?.name ?? 'Тур'), centerTitle: true),
      body: _loading
          ? const LoadingIndicator()
          : _tour == null
              ? const Center(child: Text('Тур не найден'))
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_tour!.name,
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.location_on, _tour!.destination),
                        _buildInfoRow(
                            Icons.access_time, '${_tour!.durationDays} дней'),
                        _buildInfoRow(Icons.calendar_today,
                            '${_tour!.startDate.toLocal().toString().split(' ')[0]} - ${_tour!.endDate.toLocal().toString().split(' ')[0]}'),
                        _buildInfoRow(Icons.attach_money,
                            '${_tour!.price.toStringAsFixed(0)} ₽ за человека'),
                        _buildInfoRow(Icons.people,
                            'Доступно мест: ${_tour!.availableSlots}'),
                        const SizedBox(height: 16),
                        const Text('Описание',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(_tour!.description,
                            style: const TextStyle(height: 1.4)),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _tour!.availableSlots > 0
                                    ? () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (_) =>
                                                  BookingScreen(tour: _tour!)),
                                        )
                                    : null,
                                child: const Text('Забронировать'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed:
                                    _isReviewing ? null : _showReviewDialog,
                                child: const Text('Написать отзыв'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text('Отзывы (${_reviews.length})',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        if (_reviews.isEmpty)
                          const Center(
                              child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Text('Пока нет отзывов, будьте первым!'),
                          ))
                        else
                          ..._reviews.map((r) => ReviewCard(review: r)),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}
