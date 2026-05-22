import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../../providers/user_provider.dart';
import '../../services/restaurant_service.dart';
import '../../services/order_service.dart';
import '../../services/menu_service.dart';
import '../../services/ws_service.dart';
import '../../models/models.dart';
import '../../widgets/order_notification_banner.dart';
import '../onboarding/login_screen.dart';
import '../../core/token_storage.dart';

class RestaurantDashboard extends StatefulWidget {
  const RestaurantDashboard({super.key});

  @override
  State<RestaurantDashboard> createState() => _RestaurantDashboardState();
}

class _IncomingOrderCard extends StatefulWidget {
  final OrderModel order;
  final int selectedPrepTime;
  final ValueChanged<int> onPrepSelected;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _IncomingOrderCard({
    required this.order,
    required this.selectedPrepTime,
    required this.onPrepSelected,
    required this.onAccept,
    required this.onReject,
  });

  @override
  State<_IncomingOrderCard> createState() => _IncomingOrderCardState();
}

class _IncomingOrderCardState extends State<_IncomingOrderCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 90),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.order.orderItems.isEmpty
        ? widget.order.items.map((i) => '${i['name']} x${i['quantity']}').join('\n')
        : widget.order.orderItems.map((i) => '${i.name} x${i.quantity}').join('\n');
        
    final displayId = widget.order.id.length > 6 
        ? widget.order.id.substring(widget.order.id.length - 6).toUpperCase() 
        : widget.order.id.toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEF3F2F).withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFEF3F2F).withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF3F2F),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'NEW ORDER',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '#$displayId',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF151515),
                      ),
                    ),
                  ],
                ),
                Text(
                  '₹${widget.order.totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFEF3F2F),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'ITEMS',
              style: TextStyle(
                color: Color(0xFF999999),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              items,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF1F1F1F),
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
            const Divider(height: 24, color: Color(0xFFF3F3F3)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.order.paymentMethod.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF777777),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  'Distance: ~500m',
                  style: TextStyle(
                    color: Color(0xFF777777),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            AnimatedBuilder(
              animation: _controller,
              builder: (_, __) {
                final left = (90 - (_controller.value * 90)).ceil();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Auto-reject in ${left}s',
                          style: const TextStyle(
                            color: Color(0xFFEF3F2F),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Icon(
                          Icons.timer_outlined,
                          color: Color(0xFFEF3F2F),
                          size: 14,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: 1 - _controller.value,
                        backgroundColor: const Color(0xFFEF3F2F).withOpacity(0.1),
                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFEF3F2F)),
                        minHeight: 5,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'ESTIMATED PREPARATION TIME',
              style: TextStyle(
                color: Color(0xFF999999),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [15, 20, 25, 30].map((time) {
                  final selected = widget.selectedPrepTime == time;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text('$time min'),
                      selected: selected,
                      onSelected: (_) => widget.onPrepSelected(time),
                      selectedColor: const Color(0xFF0F0F0F),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : const Color(0xFF1F1F1F),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: selected ? const Color(0xFF0F0F0F) : const Color(0xFFE2E2E2),
                          width: 1.5,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF3F2F),
                      side: const BorderSide(color: Color(0xFFEF3F2F), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Reject',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: widget.onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF3F2F),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Accept',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RestaurantDashboardState extends State<RestaurantDashboard> {
  StreamSubscription<Map<String, dynamic>>? _wsSub;
  List<OrderModel> _orders = [];
  final List<OrderModel> _incomingOrders = [];
  RestaurantModel? _restaurant;
  bool _isLoading = true;
  int _selectedPrepTime = 20;
  int _menuItemsCount = 0;
  bool _isMockData = false;

  static bool _wsStarted = false;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
    if (!_wsStarted) {
      _wsStarted = true;
      _initWs();
    }
  }

  List<OrderModel> _getMockOrders() {
    final now = DateTime.now();
    return [
      OrderModel(
        id: "BX1024",
        customerId: "Rahul",
        restaurantId: "mock-res",
        town: "Hyderabad",
        items: [
          {"name": "Chicken Biryani", "quantity": 1, "price": 229.0},
          {"name": "Coke", "quantity": 1, "price": 60.0}
        ],
        orderItems: [
          OrderItemModel(itemId: "m1", name: "Chicken Biryani", quantity: 1, price: 229.0, totalPrice: 229.0),
          OrderItemModel(itemId: "m6", name: "Coke", quantity: 1, price: 60.0, totalPrice: 60.0),
        ],
        totalAmount: 289.0,
        paymentMethod: "Paid Online",
        landmark: "Near Metro",
        status: "confirmed",
        createdAt: now.subtract(const Duration(minutes: 2)),
      ),
      OrderModel(
        id: "BX1025",
        customerId: "Ananya",
        restaurantId: "mock-res",
        town: "Hyderabad",
        items: [
          {"name": "Masala Dosa", "quantity": 2, "price": 89.0},
          {"name": "Filter Coffee", "quantity": 1, "price": 35.0}
        ],
        orderItems: [
          OrderItemModel(itemId: "m3", name: "Masala Dosa", quantity: 2, price: 89.0, totalPrice: 178.0),
          OrderItemModel(itemId: "m7", name: "Filter Coffee", quantity: 1, price: 35.0, totalPrice: 35.0),
        ],
        totalAmount: 213.0,
        paymentMethod: "COD",
        landmark: "Apt 4B",
        status: "preparing",
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
      OrderModel(
        id: "BX1026",
        customerId: "Kiran",
        restaurantId: "mock-res",
        town: "Hyderabad",
        items: [
          {"name": "Paneer Butter Masala", "quantity": 1, "price": 199.0},
          {"name": "Butter Naan", "quantity": 3, "price": 46.0}
        ],
        orderItems: [
          OrderItemModel(itemId: "m4", name: "Paneer Butter Masala", quantity: 1, price: 199.0, totalPrice: 199.0),
          OrderItemModel(itemId: "m8", name: "Butter Naan", quantity: 3, price: 46.0, totalPrice: 138.0),
        ],
        totalAmount: 337.0,
        paymentMethod: "Paid Online",
        landmark: "Gachibowli",
        status: "pickup_ready",
        createdAt: now.subtract(const Duration(minutes: 8)),
      ),
    ];
  }

  Future<void> _initWs() async {
    final role = await TokenStorage.getRole();
    debugPrint('RestaurantDashboard: initWs role=$role');
    if (role != 'RESTAURANT_PARTNER' && role != 'restaurant') {
      debugPrint('RestaurantDashboard: skipping WS — wrong role $role');
      return;
    }
    WsService.instance.connectRestaurantOrders();
    _wsSub = WsService.instance.restaurantOrderStream.listen(_handleWsEvent);
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    WsService.instance.disconnectRestaurantOrders();
    super.dispose();
  }

  void _handleWsEvent(Map<String, dynamic> event) {
    final type = (event['type'] ?? event['event'] ?? '').toString();
    if (event['orders'] is List) {
      final orders = (event['orders'] as List)
          .whereType<Map>()
          .map((item) => OrderModel.fromJson(Map<String, dynamic>.from(item)))
          .where((order) => order.id.isNotEmpty)
          .toList();
      if (orders.isEmpty || !mounted) return;
      setState(() {
        _isMockData = false;
        for (final order in orders) {
          _orders.removeWhere((item) => item.id == order.id);
          _orders.insert(0, order);
          if (order.status == 'received') {
            _incomingOrders.removeWhere((item) => item.id == order.id);
            _incomingOrders.insert(0, order);
          }
        }
      });
      return;
    }
    final data = event['order'] ?? event['data'] ?? event;
    if (data is! Map) return;
    final order = OrderModel.fromJson(Map<String, dynamic>.from(data));
    if (order.id.isEmpty) return;
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    setState(() {
      _isMockData = false;
      _orders.removeWhere((item) => item.id == order.id);
      _orders.insert(0, order);
      if (type == 'NEW_ORDER' || order.status == 'received') {
        _incomingOrders.removeWhere((item) => item.id == order.id);
        _incomingOrders.insert(0, order);
      }
    });
    if (type == 'NEW_ORDER') {
      OrderNotificationBanner.show(
        context,
        message: 'New order from ${order.customerId.isEmpty ? 'customer' : order.customerId}!',
      );
    }
  }

  Future<void> _loadDashboard() async {
    try {
      final userProv = Provider.of<UserProvider>(context, listen: false);
      final restaurantId = userProv.phone;

      final orders = await OrderService().getOrdersForRestaurant(restaurantId);
      final restaurant = await RestaurantService().getRestaurantById(restaurantId);
      int itemsCount = 0;
      try {
        final menu = await MenuService().getMenuForRestaurant(restaurantId);
        itemsCount = menu.length;
      } catch (e) {
        debugPrint('Failed to load menu items count: $e');
      }
      
      if (mounted) {
        setState(() {
          if (orders.isEmpty) {
            _orders = _getMockOrders();
            _isMockData = true;
          } else {
            _orders = orders;
            _isMockData = false;
          }
          _restaurant = restaurant;
          _menuItemsCount = itemsCount;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _orders = _getMockOrders();
          _isMockData = true;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    if (orderId.isEmpty) {
      debugPrint('ERROR: orderId is empty, cannot update to $status');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Order ID is missing')),
        );
      }
      return;
    }
    debugPrint('Updating order $orderId to status $status');
    
    if (orderId.startsWith('BX')) {
      setState(() {
        final index = _orders.indexWhere((o) => o.id == orderId);
        if (index != -1) {
          final order = _orders[index];
          _orders[index] = OrderModel(
            id: order.id,
            customerId: order.customerId,
            restaurantId: order.restaurantId,
            town: order.town,
            items: order.items,
            orderItems: order.orderItems,
            totalAmount: order.totalAmount,
            paymentMethod: order.paymentMethod,
            landmark: order.landmark,
            status: status,
            pickupCode: order.pickupCode ?? "1234",
            deliveryOtp: order.deliveryOtp,
            createdAt: order.createdAt,
            restaurantLatitude: order.restaurantLatitude,
            restaurantLongitude: order.restaurantLongitude,
            customerLatitude: order.customerLatitude,
            customerLongitude: order.customerLongitude,
            partnerLatitude: order.partnerLatitude,
            partnerLongitude: order.partnerLongitude,
            restaurantName: order.restaurantName,
            restaurantAddress: order.restaurantAddress,
            partnerName: order.partnerName,
            partnerPhone: order.partnerPhone,
            partnerVehicleNumber: order.partnerVehicleNumber,
            partnerRating: order.partnerRating,
            itemsTotal: order.itemsTotal,
            deliveryFee: order.deliveryFee,
            totalPaid: order.totalPaid,
            estimatedMinutes: order.estimatedMinutes,
          );
        }
      });
      return;
    }
    try {
      if (status == 'confirmed') {
        await OrderService().acceptRestaurantOrder(orderId, preparationTime: _selectedPrepTime);
      } else if (status == 'cancelled') {
        await OrderService().rejectRestaurantOrder(orderId);
      } else if (status == 'preparing') {
        await OrderService().markRestaurantPreparing(orderId);
      } else if (status == 'pickup_ready') {
        await OrderService().markRestaurantReady(orderId);
      }
      _incomingOrders.removeWhere((order) => order.id == orderId);
      _loadDashboard(); // Refresh
    } catch (e) {
      debugPrint('Order update failed for $orderId: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error updating order: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    R.init(context);
    final userProv = Provider.of<UserProvider>(context);
    final restaurantId = userProv.phone;
    
    final isOpen = _restaurant?.isOpen ?? false;

    if (_isLoading && _orders.isEmpty && _restaurant == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F0F0F),
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFEF3F2F)),
          ),
        ),
      );
    }

    // Calculate stats
    final today = DateTime.now();
    final todayOrders = _orders.where((o) => o.createdAt.day == today.day && o.createdAt.month == today.month && o.createdAt.year == today.year).toList();
    final revenue = todayOrders.where((o) => o.status == 'delivered').fold(0.0, (sum, o) => sum + o.totalAmount);
    
    // Filter active orders
    final activeOrders = _orders.where((o) => o.status != 'delivered' && o.status != 'cancelled' && o.status != 'received').toList();

    // Fallback/mock values if backend data is empty
    final displayTodayOrders = _isMockData ? 8 : todayOrders.length;
    final displayRevenue = _isMockData ? 3420.0 : revenue;
    final displayMenuItems = _isMockData ? 18 : (_menuItemsCount == 0 ? 18 : _menuItemsCount);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: Container(
        color: const Color(0xFFF8F8F8),
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(userProv, _restaurant?.shopName, isOpen, restaurantId),
              Transform.translate(
                offset: const Offset(0, -18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsGrid(displayTodayOrders, displayRevenue, activeOrders.length, displayMenuItems),
                    const SizedBox(height: 16),
                    if (_incomingOrders.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Text(
                          'Incoming Orders',
                          style: TextStyle(
                            fontSize: R.sp(5.0),
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF151515),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Column(
                          children: _incomingOrders.map((order) => _IncomingOrderCard(
                            order: order,
                            selectedPrepTime: _selectedPrepTime,
                            onPrepSelected: (value) => setState(() => _selectedPrepTime = value),
                            onAccept: () => _updateOrderStatus(order.id, 'confirmed'),
                            onReject: () => _updateOrderStatus(order.id, 'cancelled'),
                          )).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Active Orders',
                            style: TextStyle(
                              fontSize: R.sp(5.0),
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF151515),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF3F2F).withOpacity(0.08),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${activeOrders.length} Active',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFEF3F2F),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: activeOrders.isEmpty
                          ? _buildEmptyState()
                          : _buildKanban(activeOrders),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(UserProvider userProv, String? restaurantName, bool isOpen, String restaurantId) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF090909),
            Color(0xFF181818),
            Color(0xFF2A0B0B),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 38,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Blur Glow blob
          Positioned(
            right: -50,
            top: -60,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEF3F2F).withOpacity(0.35),
                    blurRadius: 28,
                    spreadRadius: 28,
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/bitex99_logo.png',
                        height: 24,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Text(
                            'BiteX99.in',
                            style: TextStyle(
                              color: Color(0xFFEF3F2F),
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          );
                        },
                      ),
                      const Spacer(),
                      // Status Pill
                      GestureDetector(
                        onTap: () async {
                          try {
                            await RestaurantService().toggleOnlineStatus(restaurantId, !isOpen);
                            _loadDashboard();
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                            }
                          }
                        },
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white.withOpacity(0.12), width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isOpen ? const Color(0xFF22C55E) : const Color(0xFFEF3F2F),
                                  boxShadow: isOpen
                                      ? [
                                          BoxShadow(
                                            color: const Color(0xFF22C55E).withOpacity(0.9),
                                            blurRadius: 12,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : [],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isOpen ? 'Online' : 'Offline',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Logout Button
                      GestureDetector(
                        onTap: () {
                          userProv.logout();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginScreen(town: '')),
                            (route) => false,
                          );
                        },
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF3F2F).withOpacity(0.12),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFEF3F2F).withOpacity(0.25), width: 1),
                          ),
                          child: const Icon(
                            Icons.logout,
                            color: Color(0xFFEF3F2F),
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    "Welcome back",
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    restaurantName != null && restaurantName.isNotEmpty
                        ? restaurantName
                        : "Partner Dashboard",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(int todayOrders, double revenue, int activeOrders, int menuItems) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.02,
        children: [
          _buildStatCard(
            title: "Today's Orders",
            value: "$todayOrders",
            subtitle: "Updated just now",
            icon: Icons.receipt_long_outlined,
          ),
          _buildStatCard(
            title: "Revenue",
            value: "₹${revenue.toStringAsFixed(0)}",
            subtitle: "Today",
            icon: Icons.currency_rupee,
          ),
          _buildStatCard(
            title: "Active Orders",
            value: "$activeOrders",
            subtitle: "Live orders",
            icon: Icons.shopping_bag_outlined,
          ),
          _buildStatCard(
            title: "Menu Items",
            value: "$menuItems",
            subtitle: "Available",
            icon: Icons.restaurant_menu_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.04), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF3F2F).withOpacity(0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFFEF3F2F),
                  size: 18,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF3F2F).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.arrow_upward, size: 10, color: Color(0xFFEF3F2F)),
                    const SizedBox(width: 2),
                    Text(
                      "+12%",
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFFEF3F2F),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF777777),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    color: Color(0xFF151515),
                    fontWeight: FontWeight.w900,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF999999),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.black.withOpacity(0.04), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 34,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFEF3F2F).withOpacity(0.10),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.receipt_long,
              color: Color(0xFFEF3F2F),
              size: 36,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "No active orders right now",
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: Color(0xFF151515),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            "Stay online. New customer orders will appear here instantly.",
            style: TextStyle(
              color: Color(0xFF777777),
              fontSize: 14,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEF3F2F).withOpacity(0.08),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              "Online and ready",
              style: TextStyle(
                color: Color(0xFFEF3F2F),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKanban(List<OrderModel> orders) {
    final columns = {
      'confirmed': 'CONFIRMED',
      'preparing': 'PREPARING',
      'pickup_ready': 'READY',
    };
    return Column(
      children: columns.entries.map((entry) {
        final list = orders.where((order) => order.status == entry.key).toList();
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.black.withOpacity(0.04), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${entry.value} (${list.length})',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: Color(0xFF151515),
                      letterSpacing: 0.5,
                    ),
                  ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: entry.key == 'pickup_ready'
                          ? const Color(0xFF22C55E)
                          : entry.key == 'preparing'
                              ? Colors.orange
                              : const Color(0xFFEF3F2F),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    'No orders in this stage',
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                ...list.map((order) => _buildOrderCard(context, order)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    Color accentColor = order.status == 'confirmed'
        ? const Color(0xFFEF3F2F)
        : order.status == 'preparing'
            ? const Color(0xFFEF3F2F)
            : const Color(0xFF22C55E);

    String itemsText = order.items.isEmpty && order.orderItems.isNotEmpty
        ? order.orderItems.map((i) => '${i.name} × ${i.quantity}').join(', ')
        : order.items.map((i) => '${i['name']} × ${i['quantity']}').join(', ');

    String customerName = order.customerId.isNotEmpty
        ? (order.customerId.length > 10 ? order.customerId.substring(0, 10) : order.customerId)
        : "Rahul";

    final elapsedMin = DateTime.now().difference(order.createdAt).inMinutes;
    final timeStr = elapsedMin <= 0 ? "Just now" : "$elapsedMin mins ago";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFF0F0F0), width: 1),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '#${order.id.length > 6 ? order.id.substring(order.id.length - 6).toUpperCase() : order.id.toUpperCase()}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF151515),
                          ),
                        ),
                        Text(
                          timeStr,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF777777),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Customer: $customerName',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF777777),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      itemsText,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                    const Divider(height: 16, color: Color(0xFFF3F3F3)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₹${order.totalAmount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFEF3F2F),
                          ),
                        ),
                        Text(
                          order.paymentMethod.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF999999),
                          ),
                        ),
                      ],
                    ),
                    if (order.status == 'confirmed') ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _updateOrderStatus(order.id, 'cancelled'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFEF3F2F),
                                side: const BorderSide(color: Color(0xFFEF3F2F), width: 1.5),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Reject',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _updateOrderStatus(order.id, 'preparing'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEF3F2F),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Accept',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else if (order.status == 'preparing') ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 38,
                        child: ElevatedButton(
                          onPressed: () => _updateOrderStatus(order.id, 'pickup_ready'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F0F0F),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Mark as Ready',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                        ),
                      ),
                    ] else if (order.status == 'pickup_ready') ...[
                      if (order.pickupCode != null && order.pickupCode!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.vpn_key_outlined, size: 14, color: Color(0xFF777777)),
                            const SizedBox(width: 6),
                            Text(
                              'Pickup Code: ${order.pickupCode}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF777777),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 38,
                        child: ElevatedButton(
                          onPressed: () => _updateOrderStatus(order.id, 'delivered'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF3F2F),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Mark Picked Up',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
