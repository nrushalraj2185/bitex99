import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/local_storage.dart';
import '../models/models.dart';
import '../services/restaurant_service.dart';
import 'auth_provider.dart';

final restaurantsProvider =
    AsyncNotifierProvider<RestaurantsController, List<RestaurantModel>>(
  RestaurantsController.new,
);

class RestaurantsController extends AsyncNotifier<List<RestaurantModel>> {
  final _service = RestaurantService();

  Timer? _pollingTimer;

  @override
  Future<List<RestaurantModel>> build() async {
    final user = ref.watch(authProvider).valueOrNull;
    final town = user?.town.isNotEmpty == true
        ? user!.town
        : LocalStorage.preferences.get('town', defaultValue: 'KR Nagar').toString();
    final cached = LocalStorage.restaurants.get(town);
    if (cached is List) {
      state = AsyncData(cached
          .whereType<Map>()
          .map((item) => RestaurantModel.fromJson(Map<String, dynamic>.from(item)))
          .toList());
    }
    
    // Auto-refresh every 15 seconds for real-time online/offline status sync
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      refreshRestaurants(town: town);
    });
    ref.onDispose(() => _pollingTimer?.cancel());

    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.none) {
      return state.valueOrNull ?? [];
    }
    return refreshRestaurants(town: town);
  }

  Future<List<RestaurantModel>> refreshRestaurants({String? town}) async {
    final resolvedTown = town ??
        ref.read(authProvider).valueOrNull?.town ??
        LocalStorage.preferences.get('town', defaultValue: 'KR Nagar').toString();
    var restaurants = await _service.getRestaurantsByTown(resolvedTown);
    
    // Auto-initialize sample data if empty (as requested)
    if (restaurants.isEmpty) {
      final sample = RestaurantModel(
        id: 'royal-biryani-house',
        shopName: 'Royal Biryani House',
        ownerName: 'Admin',
        phone: '1234567890',
        email: 'admin@royal.com',
        town: resolvedTown,
        address: '$resolvedTown, Mysuru',
        cuisineType: 'Biryani, Mughlai',
        fssaiNumber: '12345678901234',
        status: 'approved',
        isOpen: true,
        deliveryFee: 20.0,
        minOrderAmount: 99.0,
        restaurantImageUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?q=80&w=600&auto=format&fit=crop',
        rating: 4.8,
      );
      restaurants = [sample];
    }
    
    await LocalStorage.restaurants.put(
      resolvedTown,
      restaurants.map((restaurant) => restaurant.toMap()..['id'] = restaurant.id).toList(),
    );
    state = AsyncData(restaurants);
    return restaurants;
  }
}
