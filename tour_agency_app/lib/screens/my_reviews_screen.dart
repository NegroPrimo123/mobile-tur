import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/review.dart';
import '../widgets/review_card.dart';
import '../widgets/loading_indicator.dart';

class MyReviewsScreen extends StatefulWidget {
  @override
  _MyReviewsScreenState createState() => _MyReviewsScreenState();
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
    if (res.success && res.data != null) {
      setState(() {
        _reviews = res.data!;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _deleteReview(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Удалить отзыв?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false), child: Text('Нет')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true), child: Text('Да')),
        ],
      ),
    );
    if (confirm != true) return;
    final res = await _api.deleteReview(id);
    if (res.success) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Отзыв удалён')));
      _loadReviews();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(res.error ?? 'Ошибка')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Мои отзывы')),
      body: _loading
          ? LoadingIndicator()
          : _reviews.isEmpty
              ? Center(child: Text('Вы ещё не оставляли отзывы'))
              : ListView.builder(
                  itemCount: _reviews.length,
                  itemBuilder: (ctx, i) => ReviewCard(
                    review: _reviews[i],
                    showTourName: true,
                    onDelete: () => _deleteReview(_reviews[i].id),
                  ),
                ),
    );
  }
}
