class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;
  final int? count;

  ApiResponse({required this.success, this.data, this.error, this.count});

  factory ApiResponse.fromJson(
      Map<String, dynamic> json, T Function(dynamic) fromJson) {
    if (json['success'] == true) {
      if (json['data'] != null) {
        return ApiResponse<T>(
          success: true,
          data: fromJson(json['data']),
          count: json['count'],
        );
      } else {
        return ApiResponse<T>(success: true);
      }
    } else {
      return ApiResponse<T>(
        success: false,
        error: json['error'] ?? 'Unknown error',
      );
    }
  }
}
