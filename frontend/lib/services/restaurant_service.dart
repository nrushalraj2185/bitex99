// Restaurant Service with local mode support
import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../core/api_constants.dart';
import '../core/local_storage.dart';
import '../core/token_storage.dart';
import '../models/models.dart';

/// Replaces Firestore restaurant streams and writes.
class RestaurantService {
  final Dio _dio = apiClient.client;

  Map<String, dynamic> _objectPayload(dynamic data) {
    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      return data['data'] as Map<String, dynamic>;
    }
    return data as Map<String, dynamic>;
  }

  // Replaces: DatabaseService.getRestaurantsByTown() Firestore stream
  // Callers: use FutureBuilder + Timer.periodic(30s) for refresh
  Future<List<RestaurantModel>> getRestaurantsByTown(String town) async {
    // Local mode fallback
    if (await TokenStorage.isLocalMode()) {
      final cached = LocalStorage.restaurants.get(town) as List<dynamic>?;
      return cached?.map((r) => RestaurantModel.fromJson(r as Map<String, dynamic>)).toList() ?? [];
    }
    final response = await _dio.get('${ApiConstants.restaurants}?town=$town');
    final List restaurants = response.data['restaurants'] ?? [];
    return restaurants.map((r) => RestaurantModel.fromJson(r)).toList();
  }

  Future<RestaurantModel?> getRestaurantById(String id) async {
    try {
      if (await TokenStorage.isLocalMode()) {
        final town = LocalStorage.preferences.get('town', defaultValue: '') as String;
        final cached = LocalStorage.restaurants.get(town) as List<dynamic>?;
        if (cached != null) {
          for (final item in cached) {
            final map = item as Map<String, dynamic>;
            if (map['id'] == id) {
              return RestaurantModel.fromJson(map);
            }
          }
        }
        return null;
      }
      final response = await _dio.get('${ApiConstants.restaurants}/$id');
      return RestaurantModel.fromJson(_objectPayload(response.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  // Replaces: Firestore stream for restaurant status — poll with Timer.periodic
  Future<RestaurantModel?> getRestaurantStream(String restaurantId) async {
    return getRestaurantById(restaurantId);
  }

  Future<RestaurantModel> registerRestaurant(Map<String, dynamic> data) async {
    // Local mode: store restaurant locally without backend call
    if (await TokenStorage.isLocalMode()) {
      // Create model from provided data
      final restaurant = RestaurantModel.fromJson(data);
      // Persist to local storage under the town key
      final town = data['town']?.toString() ?? '';
      final existing = (LocalStorage.restaurants.get(town) as List<dynamic>?) ?? [];
      final updated = [...existing, restaurant.toMap()];
      await LocalStorage.restaurants.put(town, updated);
      return restaurant;
    }
    // Fallback to backend API call
    final response = await _dio.post(ApiConstants.restaurants, data: data);
    return RestaurantModel.fromJson(_objectPayload(response.data));
  }

  Future<void> toggleOnlineStatus(String restaurantId, bool isOpen) async {
    await _dio.put('${ApiConstants.restaurants}/$restaurantId/online-status', data: {'isOpen': isOpen});
  }

  Future<void> updateRestaurantStatus(String restaurantId, String status, {String? rejectionReason}) async {
    await _dio.put('${ApiConstants.restaurants}/$restaurantId/status', data: {
      'status': status,
      if (rejectionReason != null) 'rejectionReason': rejectionReason,
    });
  }

  Future<List<RestaurantModel>> getPendingRestaurants() async {
    final response = await _dio.get('${ApiConstants.adminRestaurants}/pending');
    final List list = response.data['restaurants'] ?? response.data['data'] ?? [];
    return list.map((r) => RestaurantModel.fromJson(r)).toList();
  }
}
