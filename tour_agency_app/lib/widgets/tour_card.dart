import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/tour.dart';

class TourCard extends StatelessWidget {
  final Tour tour;
  final VoidCallback onTap;

  TourCard({required this.tour, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd.MM.yyyy');
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(Icons.airplane_ticket),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        title: Text(tour.name, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${tour.destination} | ${tour.durationDays} дн.'),
            Text(
                '${dateFormat.format(tour.startDate)} - ${dateFormat.format(tour.endDate)}'),
            Text(
                '${tour.price.toStringAsFixed(0)} ₽ | Мест: ${tour.availableSlots}'),
          ],
        ),
        trailing: Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
