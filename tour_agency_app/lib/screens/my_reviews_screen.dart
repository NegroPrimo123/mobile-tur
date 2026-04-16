import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/review.dart';
import '../widgets/review_card.dart';
import '../widgets/loading_indicator.dart';

class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({super.key});

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  final ApiService _api = ApiService();
  List<Review> _reviews = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() => _loading = true);
    final res = await _api.getMyReviews();
    if (res.success && res.data != null && mounted) {
      setState(() {
        _reviews = res.data!;
        _loading = false;
      });
    } else if (mounted) {
      setState(() => _loading = false);
    }
  }

  Future<void> _deleteReview(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить отзыв?'),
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
    final res = await _api.deleteReview(id);
    if (res.success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Отзыв удалён')),
      );
      _loadReviews();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.error ?? 'Ошибка удаления')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мои отзывы'), centerTitle: true),
      body: _loading
          ? const LoadingIndicator()
          : _reviews.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star_border,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text('Вы ещё не оставляли отзывы',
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
                  onRefresh: _loadReviews,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _reviews.length,
                    itemBuilder: (ctx, i) => ReviewCard(
                      review: _reviews[i],
                      showTourName: true,
                      onDelete: () => _deleteReview(_reviews[i].id),
                    ),
                  ),
                ),
    );
  }
}
