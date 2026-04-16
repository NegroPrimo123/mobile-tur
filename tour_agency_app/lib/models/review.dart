class Review {
  final int id;
  final int clientId;
  final int tourId;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final String? tourName;
  final String? clientFirstName;
  final String? clientLastName;

  Review({
    required this.id,
    required this.clientId,
    required this.tourId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.tourName,
    this.clientFirstName,
    this.clientLastName,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic date) {
      if (date == null) return DateTime.now();
      try {
        return DateTime.parse(date.toString());
      } catch (e) {
        return DateTime.now();
      }
    }

    return Review(
      id: json['id'] ?? 0,
      clientId: json['client_id'] ?? 0,
      tourId: json['tour_id'] ?? 0,
      rating: json['rating'] ?? 0,
      comment: json['comment'] ?? '',
      createdAt: parseDate(json['created_at']),
      tourName: json['tour_name'],
      clientFirstName: json['client_first_name'],
      clientLastName: json['client_last_name'],
    );
  }
}
