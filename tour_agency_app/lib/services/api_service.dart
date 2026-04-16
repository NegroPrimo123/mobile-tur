import 'dart:convert';
import 'dart:ui';
import 'package:http/http.dart' as http;
import '../models/tour.dart';
import '../models/client.dart';
import '../models/booking.dart';
import '../models/review.dart';
import '../models/api_response.dart';
import 'storage_service.dart';
import '../utils/constants.dart';

class ApiService {
  final StorageService _storage = StorageService();

  // Глобальный обработчик 401 – будет установлен из main.dart
  static VoidCallback? onUnauthorized;

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> _request(String method, String endpoint,
      {dynamic body}) async {
    final url = Uri.parse('${Constants.apiBaseUrl}$endpoint');
    final headers = await _getHeaders();
    http.Response response;
    switch (method) {
      case 'GET':
        response = await http.get(url, headers: headers);
        break;
      case 'POST':
        response =
            await http.post(url, headers: headers, body: jsonEncode(body));
        break;
      case 'PUT':
        response =
            await http.put(url, headers: headers, body: jsonEncode(body));
        break;
      case 'DELETE':
        response = await http.delete(url, headers: headers);
        break;
      default:
        throw Exception('Invalid method');
    }
    // Если 401 – вызываем колбек
    if (response.statusCode == 401 && onUnauthorized != null) {
      onUnauthorized!();
    }
    return response;
  }

  // Auth (без изменений)
  Future<ApiResponse<Client>> register(Map<String, dynamic> data) async {
    final response = await _request('POST', '/clients/register', body: data);
    if (response.statusCode == 201) {
      final json = jsonDecode(response.body);
      final token = json['token'];
      final clientJson = json['data'];
      if (token != null) await _storage.saveToken(token);
      if (clientJson != null) {
        final client = Client.fromJson(clientJson);
        await _storage.saveUserId(client.id);
        return ApiResponse<Client>(success: true, data: client);
      }
    }
    return ApiResponse<Client>(success: false, error: 'Registration failed');
  }

  Future<ApiResponse<Client>> login(String email, String password) async {
    final response = await _request('POST', '/clients/login',
        body: {'email': email, 'password': password});
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final token = json['token'];
      final clientJson = json['data'];
      if (token != null) await _storage.saveToken(token);
      if (clientJson != null) {
        final client = Client.fromJson(clientJson);
        await _storage.saveUserId(client.id);
        return ApiResponse<Client>(success: true, data: client);
      }
    }
    return ApiResponse<Client>(success: false, error: 'Invalid credentials');
  }

  // Tours (без изменений)
  Future<ApiResponse<List<Tour>>> getTours() async {
    final response = await _request('GET', '/tours');
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        final List<Tour> tours =
            (json['data'] as List).map((item) => Tour.fromJson(item)).toList();
        return ApiResponse<List<Tour>>(
            success: true, data: tours, count: json['count']);
      } else {
        return ApiResponse<List<Tour>>(
            success: false, error: json['error'] ?? 'Failed to load tours');
      }
    }
    return ApiResponse<List<Tour>>(success: false, error: 'Server error');
  }

  Future<ApiResponse<Tour>> getTour(int id) async {
    final response = await _request('GET', '/tours/$id');
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return ApiResponse<Tour>.fromJson(json, (data) => Tour.fromJson(data));
    }
    return ApiResponse<Tour>(success: false, error: 'Tour not found');
  }

  // Bookings (без изменений)
  Future<ApiResponse<Booking>> createBooking(
      int tourId, int numberOfPeople) async {
    final userId = await _storage.getUserId();
    if (userId == null)
      return ApiResponse(success: false, error: 'Not logged in');
    final body = {
      'client_id': userId,
      'tour_id': tourId,
      'number_of_people': numberOfPeople,
    };
    final response = await _request('POST', '/bookings', body: body);
    if (response.statusCode == 201) {
      final json = jsonDecode(response.body);
      return ApiResponse<Booking>.fromJson(
          json, (data) => Booking.fromJson(data));
    }
    return ApiResponse<Booking>(success: false, error: 'Booking failed');
  }

  Future<ApiResponse<List<Booking>>> getMyBookings() async {
    final userId = await _storage.getUserId();
    if (userId == null) {
      return ApiResponse<List<Booking>>(success: false, error: 'Not logged in');
    }
    final response = await _request('GET', '/bookings/client/$userId');
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        final List<Booking> bookings = (json['data'] as List)
            .map((item) => Booking.fromJson(item))
            .toList();
        return ApiResponse<List<Booking>>(
            success: true, data: bookings, count: json['count']);
      } else {
        return ApiResponse<List<Booking>>(
            success: false, error: json['error'] ?? 'Failed to load bookings');
      }
    }
    return ApiResponse<List<Booking>>(success: false, error: 'Server error');
  }

  Future<ApiResponse<Booking>> cancelBooking(int bookingId) async {
    final response = await _request('PUT', '/bookings/$bookingId/cancel');
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return ApiResponse<Booking>.fromJson(
          json, (data) => Booking.fromJson(data));
    }
    return ApiResponse<Booking>(success: false, error: 'Cancellation failed');
  }

  // Reviews (без изменений)
  Future<ApiResponse<Review>> createReview(
      int tourId, int rating, String comment) async {
    final userId = await _storage.getUserId();
    if (userId == null)
      return ApiResponse(success: false, error: 'Not logged in');
    final body = {
      'client_id': userId,
      'tour_id': tourId,
      'rating': rating,
      'comment': comment,
    };
    final response = await _request('POST', '/reviews', body: body);
    if (response.statusCode == 201) {
      final json = jsonDecode(response.body);
      return ApiResponse<Review>.fromJson(
          json, (data) => Review.fromJson(data));
    }
    return ApiResponse<Review>(success: false, error: 'Failed to post review');
  }

  Future<ApiResponse<List<Review>>> getTourReviews(int tourId) async {
    final response = await _request('GET', '/reviews/tour/$tourId');
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final reviewsData = json['data']['reviews'];
      final list =
          (reviewsData as List).map((r) => Review.fromJson(r)).toList();
      return ApiResponse<List<Review>>(success: true, data: list);
    }
    return ApiResponse<List<Review>>(
        success: false, error: 'Failed to load reviews');
  }

  Future<ApiResponse<List<Review>>> getMyReviews() async {
    final userId = await _storage.getUserId();
    if (userId == null) {
      return ApiResponse<List<Review>>(success: false, error: 'Not logged in');
    }
    final response = await _request('GET', '/reviews/client/$userId');
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['success'] == true && json['data'] != null) {
        final List<Review> reviews = (json['data'] as List)
            .map((item) => Review.fromJson(item))
            .toList();
        return ApiResponse<List<Review>>(
            success: true, data: reviews, count: json['count']);
      } else {
        return ApiResponse<List<Review>>(
            success: false, error: json['error'] ?? 'Failed to load reviews');
      }
    }
    return ApiResponse<List<Review>>(success: false, error: 'Server error');
  }

  Future<ApiResponse<void>> deleteReview(int reviewId) async {
    final response = await _request('DELETE', '/reviews/$reviewId');
    if (response.statusCode == 200) {
      return ApiResponse<void>(success: true);
    }
    return ApiResponse<void>(success: false, error: 'Failed to delete review');
  }

  // Profile (без изменений)
  Future<ApiResponse<Client>> getProfile(int userId) async {
    final response = await _request('GET', '/clients/$userId');
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return ApiResponse<Client>.fromJson(
          json, (data) => Client.fromJson(data));
    }
    return ApiResponse<Client>(success: false, error: 'Failed to load profile');
  }

  Future<ApiResponse<Client>> updateProfile(Map<String, dynamic> data) async {
    final userId = await _storage.getUserId();
    if (userId == null)
      return ApiResponse(success: false, error: 'Not logged in');
    final response = await _request('PUT', '/clients/$userId', body: data);
    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return ApiResponse<Client>.fromJson(
          json, (data) => Client.fromJson(data));
    }
    return ApiResponse<Client>(success: false, error: 'Update failed');
  }

  // Logout
  Future<void> logout() async {
    await _storage.clear();
  }
}
