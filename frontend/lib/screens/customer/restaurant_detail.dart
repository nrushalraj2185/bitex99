import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/models.dart';
import '../../providers/cart_provider.dart';
import '../../providers/restaurants_provider.dart';
import '../../data/restaurants.dart';
import '../../services/menu_service.dart';
import '../../utils/responsive.dart';
import '../../widgets/floating_nav_bar.dart';
import '../../widgets/global_cart_bar.dart';

class RestaurantDetail extends ConsumerStatefulWidget {
  final String restaurantId;
  final RestaurantModel? restaurant;

  const RestaurantDetail({
    super.key,
    required this.restaurantId,
    this.restaurant,
  });

  @override
  ConsumerState<RestaurantDetail> createState() => _RestaurantDetailState();
}

class _RestaurantDetailState extends ConsumerState<RestaurantDetail> {
  List<MenuItemModel> _menuItems = [];
  bool _isLoadingMenu = true;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  @override
  void didUpdateWidget(covariant RestaurantDetail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.restaurantId != widget.restaurantId) {
      setState(() {
        _isLoadingMenu = true;
        _menuItems = [];
      });
      _loadMenu();
    }
  }

  Future<void> _loadMenu() async {
    try {
      final items = await MenuService().getMenuForRestaurant(widget.restaurantId);
      if (mounted) {
        setState(() {
          if (items.isNotEmpty) {
            _menuItems = items;
          }
          _isLoadingMenu = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoadingMenu = false;
        });
      }
    }
  }

  RestaurantModel? _getResolvedRestaurant(List<RestaurantModel> activeRestaurants) {
    if (widget.restaurant != null) return widget.restaurant;

    // Search active restaurants
    final activeMatch = activeRestaurants.firstWhere(
      (r) => r.id == widget.restaurantId,
      orElse: () => RestaurantModel(id: '', shopName: '', ownerName: '', phone: '', email: '', town: '', address: '', cuisineType: '', fssaiNumber: '', status: ''),
    );
    if (activeMatch.id.isNotEmpty) return activeMatch;

    // Search mock restaurants list
    final mockMatch = mockRestaurantsList.firstWhere(
      (r) => r.id == widget.restaurantId,
      orElse: () => RestaurantModel(id: '', shopName: '', ownerName: '', phone: '', email: '', town: '', address: '', cuisineType: '', fssaiNumber: '', status: ''),
    );
    if (mockMatch.id.isNotEmpty) return mockMatch;

    return null;
  }

  String _getRealisticRestaurantImage(RestaurantModel restaurant) {
    if (restaurant.restaurantImageUrl.isNotEmpty) {
      return restaurant.restaurantImageUrl;
    }
    final cuisine = restaurant.cuisineType.toLowerCase();
    if (cuisine.contains('biryani')) {
      return 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?q=80&w=600&auto=format&fit=crop';
    } else if (cuisine.contains('pizza')) {
      return 'https://images.unsplash.com/photo-1534308983496-4fabb1a015ee?q=80&w=600&auto=format&fit=crop';
    } else if (cuisine.contains('burger')) {
      return 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?q=80&w=600&auto=format&fit=crop';
    } else if (cuisine.contains('dosa') || cuisine.contains('south')) {
      return 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?q=80&w=600&auto=format&fit=crop';
    } else if (cuisine.contains('cake') || cuisine.contains('dessert') || cuisine.contains('sweet')) {
      return 'https://images.unsplash.com/photo-1587314168485-3236d6710814?q=80&w=600&auto=format&fit=crop';
    }
    return 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?q=80&w=600&auto=format&fit=crop';
  }

  int _getItemCount(String itemId, CartState cart) {
    return cart.items
        .where((cartItem) => cartItem.menuItemId == itemId)
        .fold<int>(0, (sum, cartItem) => sum + cartItem.quantity);
  }

  @override
  Widget build(BuildContext context) {
    R.init(context);
    final cart = ref.watch(cartProvider).valueOrNull ?? CartState.empty;
    final activeRestaurants = ref.watch(restaurantsProvider).valueOrNull ?? [];
    final restaurant = _getResolvedRestaurant(activeRestaurants);

    // Fallback UI when restaurant is not found
    if (restaurant == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5F5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.storefront_outlined,
                    size: 60,
                    color: Color(0xFFEF3F2F),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Restaurant Not Found',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F1F1F),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  "We couldn't find the restaurant you were looking for. It may have been closed or removed.",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF3F2F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () => context.go('/home/restaurants'),
                    child: const Text(
                      'Go Back Home',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final resolvedImageUrl = _getRealisticRestaurantImage(restaurant);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(restaurant: restaurant, imageUrl: resolvedImageUrl),
                if (!restaurant.isOpen)
                  Container(
                    width: double.infinity,
                    color: const Color(0xFFEF3F2F),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: const Text(
                      'CURRENTLY UNAVAILABLE',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: R.wp(4.0), vertical: R.hp(1.5)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoCard(restaurant),
                      const SizedBox(height: 12),
                      _buildPromoBanner(restaurant.id),
                      _buildFssaiRow(restaurant),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: Color(0xFFEEEEEE)),
                      const SizedBox(height: 20),
                      Text(
                        'Recommended for you',
                        style: TextStyle(
                          fontSize: R.sp(4.8),
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1F1F1F),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                if (_isLoadingMenu)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.0),
                      child: CircularProgressIndicator(color: Color(0xFFEF3F2F)),
                    ),
                  )
                else if (_menuItems.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40.0),
                      child: Text(
                        'No menu items available.',
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                      ),
                    ),
                  )
                else
                  ..._menuItems.map((item) => _buildMenuItemRow(item, _getItemCount(item.id, cart), restaurant.isOpen)),
                SizedBox(height: R.hp(14.0)), // padding to avoid bottom navigation/cart overlap
              ],
            ),
          ),
          const Positioned(bottom: 96, left: 16, right: 16, child: GlobalCartBar()),
          const Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: FloatingNavBar(currentIndex: 0),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(RestaurantModel restaurant) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF24963F),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      restaurant.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.star, color: Colors.white, size: 12),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${restaurant.totalRatings > 0 ? restaurant.totalRatings : 100}+ Ratings',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Container(
            height: 35,
            width: 1,
            color: Colors.grey.shade200,
          ),
          Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time_filled, color: Color(0xFFEF3F2F), size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${restaurant.avgDeliveryTime} mins',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF1F1F1F),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Delivery Time',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Container(
            height: 35,
            width: 1,
            color: Colors.grey.shade200,
          ),
          Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wallet, color: Colors.green, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '₹${mockRestaurantMetadata[restaurant.id]?.priceForOne ?? 200}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF1F1F1F),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'For One',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner(String restaurantId) {
    final meta = mockRestaurantMetadata[restaurantId];
    if (meta == null || meta.offer.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEF3F2F).withOpacity(0.15)),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_offer, color: Color(0xFFEF3F2F), size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${meta.offer} | Use code BITE99 on your order!',
                style: const TextStyle(
                  color: Color(0xFFEF3F2F),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFssaiRow(RestaurantModel restaurant) {
    if (restaurant.fssaiNumber.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        const Icon(Icons.verified, color: Colors.blue, size: 14),
        const SizedBox(width: 4),
        Text(
          'FSSAI Lic. No. ${restaurant.fssaiNumber}',
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItemRow(MenuItemModel item, int count, bool isOpen) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: item.isVeg ? Colors.green.shade600 : Colors.red.shade600,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          padding: const EdgeInsets.all(2),
                          child: Container(
                            decoration: BoxDecoration(
                              color: item.isVeg ? Colors.green.shade600 : Colors.red.shade600,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        if (item.isSpecial) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF9E6),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.5)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star, size: 10, color: Color(0xFFD4AF37)),
                                const SizedBox(width: 2),
                                Text(
                                  'Bestseller',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: const Color(0xFF8A6D00),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${item.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                    if (item.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        item.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _buildItemImageAndButton(item, count, isOpen),
            ],
          ),
          const SizedBox(height: 20),
          Divider(height: 1, color: Colors.grey.shade100),
        ],
      ),
    );
  }

  Widget _buildItemImageAndButton(MenuItemModel item, int count, bool isOpen) {
    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            item.imageUrl.isNotEmpty ? item.imageUrl : 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=150&auto=format&fit=crop',
            width: 110,
            height: 110,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              width: 110,
              height: 110,
              color: Colors.grey.shade100,
              child: const Icon(Icons.fastfood, color: Colors.grey, size: 36),
            ),
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                width: 110,
                height: 110,
                color: Colors.grey.shade100,
                child: const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFEF3F2F)),
                  ),
                ),
              );
            },
          ),
        ),
        Positioned(
          bottom: -15,
          child: Container(
            width: 85,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFEF3F2F), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: _buildAddButton(item, count, isOpen),
          ),
        ),
      ],
    );
  }

  Widget _buildAddButton(MenuItemModel item, int count, bool isOpen) {
    if (!isOpen) {
      return const Center(
        child: Text(
          'CLOSED',
          style: TextStyle(
            color: Colors.grey,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
    }
    if (!item.available) {
      return const Center(
        child: Text(
          'OUT',
          style: TextStyle(
            color: Colors.grey,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
    }
    if (count == 0) {
      return InkWell(
        onTap: () async {
          try {
            await ref.read(cartProvider.notifier).addItem(item.id, 1);
          } catch (_) {
            // Cart conflicts are shown using dialog in cart provider
          }
        },
        child: const Center(
          child: Text(
            'ADD',
            style: TextStyle(
              color: Color(0xFFEF3F2F),
              fontWeight: FontWeight.bold,
              fontSize: 14,
              letterSpacing: 0.5,
            ),
          ),
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => ref.read(cartProvider.notifier).updateQuantity(item.id, count - 1),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Icon(Icons.remove, size: 14, color: Color(0xFFEF3F2F)),
          ),
        ),
        Text(
          '$count',
          style: const TextStyle(
            color: Color(0xFFEF3F2F),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        GestureDetector(
          onTap: () => ref.read(cartProvider.notifier).updateQuantity(item.id, count + 1),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Icon(Icons.add, size: 14, color: Color(0xFFEF3F2F)),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  final RestaurantModel restaurant;
  final String imageUrl;
  const _Header({required this.restaurant, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: R.hp(28.0),
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: const Color(0xFFEF3F2F),
                child: const Center(
                  child: Icon(Icons.restaurant, color: Colors.white, size: 60),
                ),
              ),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  color: Colors.grey.shade100,
                  child: const Center(
                    child: CircularProgressIndicator(color: Color(0xFFEF3F2F)),
                  ),
                );
              },
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.5),
                    Colors.transparent,
                    Colors.black.withOpacity(0.6),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: R.hp(5.0),
            left: R.wp(4.0),
            child: SafeArea(
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.9),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF0F0F0F)),
                  onPressed: () => context.go('/home/restaurants'),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: R.hp(2.0),
            left: R.wp(5.0),
            right: R.wp(5.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  restaurant.shopName,
                  style: TextStyle(
                    fontSize: R.sp(6.0),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (restaurant.cuisineType.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    restaurant.cuisineType,
                    style: TextStyle(
                      fontSize: R.sp(3.5),
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
