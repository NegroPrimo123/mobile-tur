class Tour {
  final int id;
  final String name;
  final String description;
  final String destination;
  final int durationDays;
  final double price;
  final DateTime startDate;
  final DateTime endDate;
  final int maxCapacity;
  final int availableSlots;
  final DateTime createdAt;
  final DateTime updatedAt;

  Tour({
    required this.id,
    required this.name,
    required this.description,
    required this.destination,
    required this.durationDays,
    required this.price,
    required this.startDate,
    required this.endDate,
    required this.maxCapacity,
    required this.availableSlots,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Tour.fromJson(Map<String, dynamic> json) {
    // Безопасное преобразование цены
    double parsePrice(dynamic price) {
      if (price == null) return 0.0;
      if (price is double) return price;
      if (price is int) return price.toDouble();
      if (price is String) return double.tryParse(price) ?? 0.0;
      return 0.0;
    }

    // Безопасное преобразование даты
    DateTime parseDate(dynamic date) {
      if (date == null) return DateTime.now();
      try {
        return DateTime.parse(date.toString());
      } catch (e) {
        return DateTime.now();
      }
    }

    return Tour(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      destination: json['destination'] ?? '',
      durationDays: json['duration_days'] ?? 0,
      price: parsePrice(json['price']),
      startDate: parseDate(json['start_date']),
      endDate: parseDate(json['end_date']),
      maxCapacity: json['max_capacity'] ?? 0,
      availableSlots: json['available_slots'] ?? 0,
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
    );
  }
}
