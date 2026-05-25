import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/models.dart';
import '../services/order_service.dart';
import '../services/ws_service.dart';
import 'auth_provider.dart';

final restaurantOrdersProvider = AsyncNotifierProvider<RestaurantOrdersController, List<OrderModel>>(
  RestaurantOrdersController.new,
);

class RestaurantOrdersController extends AsyncNotifier<List<OrderModel>> {
  final _service = OrderService();
  StreamSubscription<Map<String, dynamic>>? _wsSub;
  String? _restaurantId;

  @override
  Future<List<OrderModel>> build() async {
    final user = ref.watch(authProvider).valueOrNull;
    if (user == null || (user.role != 'RESTAURANT_PARTNER' && user.role != 'restaurant')) {
      return [];
    }
    
    _restaurantId = user.phone; // or user.id depending on how it's stored
    
    _wsSub?.cancel();
    WsService.instance.connectRestaurantOrders();
    _wsSub = WsService.instance.restaurantOrderStream.listen(_handleWsEvent);
    
    ref.onDispose(() {
      _wsSub?.cancel();
      WsService.instance.disconnectRestaurantOrders();
    });

    return refreshOrders();
  }

  void _handleWsEvent(Map<String, dynamic> event) {
    refreshOrders();
  }

  Future<List<OrderModel>> refreshOrders() async {
    if (_restaurantId == null) return [];
    try {
      final orders = await _service.getOrdersForRestaurant(_restaurantId!);
      state = AsyncData(orders);
      return orders;
    } catch (e) {
      debugPrint('Failed to fetch restaurant orders: $e');
      return state.valueOrNull ?? [];
    }
  }

  Future<void> updateOrderStatus(String orderId, String newStatus, {int? prepTime}) async {
    try {
      if (newStatus == 'confirmed') {
        await _service.acceptRestaurantOrder(orderId, preparationTime: prepTime ?? 20);
      } else if (newStatus == 'cancelled') {
        await _service.rejectRestaurantOrder(orderId);
      } else if (newStatus == 'preparing') {
        await _service.markRestaurantPreparing(orderId);
      } else if (newStatus == 'pickup_ready') {
        await _service.markRestaurantReady(orderId);
      }
      await refreshOrders();
    } catch (e) {
      debugPrint('Failed to update order: $e');
      rethrow;
    }
  }
}
