class Booking {
  final int id;
  final int clientId;
  final int tourId;
  final DateTime bookingDate;
  final int numberOfPeople;
  final double totalPrice;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? tourName;
  final String? tourDestination;

  Booking({
    required this.id,
    required this.clientId,
    required this.tourId,
    required this.bookingDate,
    required this.numberOfPeople,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.tourName,
    this.tourDestination,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    // Безопасное преобразование даты
    DateTime parseDate(dynamic date) {
      if (date == null) return DateTime.now();
      try {
        return DateTime.parse(date.toString());
      } catch (e) {
        return DateTime.now();
      }
    }

    // Безопасное преобразование цены (может быть строкой или числом)
    double parsePrice(dynamic price) {
      if (price == null) return 0.0;
      if (price is double) return price;
      if (price is int) return price.toDouble();
      if (price is String) return double.tryParse(price) ?? 0.0;
      return 0.0;
    }

    return Booking(
      id: json['id'] ?? 0,
      clientId: json['client_id'] ?? 0,
      tourId: json['tour_id'] ?? 0,
      bookingDate: parseDate(json['booking_date']),
      numberOfPeople: json['number_of_people'] ?? 0,
      totalPrice: parsePrice(json['total_price']),
      status: json['status'] ?? 'pending',
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
      tourName: json['tour_name'],
      tourDestination: json['tour_destination'],
    );
  }
}
