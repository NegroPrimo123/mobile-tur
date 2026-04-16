import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/review.dart';

class ReviewCard extends StatelessWidget {
  final Review review;
  final VoidCallback? onDelete;
  final bool showTourName;

  ReviewCard({required this.review, this.onDelete, this.showTourName = false});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd.MM.yyyy');
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showTourName && review.tourName != null)
              Text(review.tourName!,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Row(
              children: [
                Row(
                  children: List.generate(
                      5,
                      (i) => Icon(
                            i < review.rating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 20,
                          )),
                ),
                Spacer(),
                if (onDelete != null)
                  IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: onDelete),
              ],
            ),
            SizedBox(height: 4),
            Text(review.comment),
            SizedBox(height: 4),
            Text(
              dateFormat.format(review.createdAt),
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
