import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/restaurants_provider.dart';
import '../../utils/responsive.dart';
import '../../data/restaurants.dart';

const Color kPrimaryRed = Color(0xFFEF3F2F);
const Color kBlack = Color(0xFF0F0F0F);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightBg = Color(0xFFF8F8F8);
const Color kDarkText = Color(0xFF1F1F1F);
const Color kMutedText = Color(0xFF777777);

class CustomerHome extends ConsumerStatefulWidget {
  const CustomerHome({super.key});

  @override
  ConsumerState<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends ConsumerState<CustomerHome> {
  final List<Map<String, String>> categoryItems = [
    {'name': 'Biryani', 'image': 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?q=80&w=150&auto=format&fit=crop'},
    {'name': 'Pizza', 'image': 'https://images.unsplash.com/photo-1513104890138-7c749659a591?q=80&w=150&auto=format&fit=crop'},
    {'name': 'Burger', 'image': 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?q=80&w=150&auto=format&fit=crop'},
    {'name': 'Dosa', 'image': 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?q=80&w=150&auto=format&fit=crop'},
    {'name': 'Rolls', 'image': 'https://images.unsplash.com/photo-1626700051175-6518c4793f4f?q=80&w=150&auto=format&fit=crop'},
    {'name': 'Chinese', 'image': 'https://images.unsplash.com/photo-1585032226651-759b368d7246?q=80&w=150&auto=format&fit=crop'},
    {'name': 'Cakes', 'image': 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?q=80&w=150&auto=format&fit=crop'},
    {'name': 'Juice', 'image': 'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?q=80&w=150&auto=format&fit=crop'},
  ];

  final List<String> filterChips = [
    'Meals',
    'Tiffin',
    'Snacks',
    'Sweets',
    'Offers',
    'Fast Delivery',
  ];
  String selectedFilter = 'Meals';

  String _getRealisticRestaurantImage(RestaurantModel restaurant) {
    if (restaurant.restaurantImageUrl.isNotEmpty) {
      return restaurant.restaurantImageUrl;
    }
    // Look up in mock list to see if we have it
    final mockMatch = mockRestaurantsList.firstWhere(
      (m) => m.id == restaurant.id || m.shopName.toLowerCase() == restaurant.shopName.toLowerCase(),
      orElse: () => RestaurantModel(id: '', shopName: '', ownerName: '', phone: '', email: '', town: '', address: '', cuisineType: '', fssaiNumber: '', status: ''),
    );
    if (mockMatch.id.isNotEmpty && mockMatch.restaurantImageUrl.isNotEmpty) {
      return mockMatch.restaurantImageUrl;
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

  Widget _buildGenZHeader(String? town) {
    final double topPadding = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF090909),
            Color(0xFF171717),
            Color(0xFF2A0909),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 35,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.antiAlias,
        children: [
          // Background blobs
          Positioned(
            right: 40,
            top: -45,
            width: 120,
            height: 120,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFEF3F2F).withOpacity(0.35),
                    const Color(0xFFEF3F2F).withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 30,
            bottom: -30,
            width: 90,
            height: 90,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withOpacity(0.08),
                    Colors.white.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          // Bottom subtle curved overlay (opacity 0.06)
          Positioned(
            bottom: -34,
            left: -40,
            right: -40,
            height: 70,
            child: Opacity(
              opacity: 0.06,
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F8F8),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(100),
                    topRight: Radius.circular(100),
                  ),
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: EdgeInsets.only(
              top: topPadding + 18,
              left: 18,
              right: 18,
              bottom: 24,
            ),
            child: Row(
              children: [
                // Logo
                Image.asset(
                  'assets/images/bitex99_logo.png',
                  height: 26,
                  fit: BoxFit.contain,
                ),
                const Spacer(),
                // Location Pill
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.12),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Color(0xFFEF3F2F),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        town?.isNotEmpty == true ? town! : 'KR Nagar',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Search icon button
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.12),
                      width: 1,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () {
                        // We could focus search or scroll to it
                      },
                      child: const Icon(
                        Icons.search,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    R.init(context);
    final restaurants = ref.watch(restaurantsProvider);
    final town = ref.watch(authProvider).valueOrNull?.town;

    return Scaffold(
      backgroundColor: kLightBg,
      body: Column(
        children: [
          _buildGenZHeader(town),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(restaurantsProvider.notifier).refreshRestaurants(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchBar(),
                    const PromoCarousel(),
                    SizedBox(height: R.hp(2.0)),
                    _buildFoodCategoryScroller(),
                    SizedBox(height: R.hp(2.0)),
                    _buildFilterChips(),
                    SizedBox(height: R.hp(2.5)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: R.wp(5.0)),
                      child: Text(
                        'Restaurants near you',
                        style: TextStyle(
                          fontSize: R.sp(4.5),
                          fontWeight: FontWeight.w800,
                          color: kDarkText,
                        ),
                      ),
                    ),
                    SizedBox(height: R.hp(1.0)),
                    restaurants.when(
                      data: (items) => items.isEmpty
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.all(R.wp(10.0)),
                                child: Text(
                                  'No restaurants found near you.',
                                  style: TextStyle(
                                    fontSize: R.sp(4.0),
                                    color: kMutedText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: items.length,
                              itemBuilder: (context, index) => _buildActualRestaurantCard(items[index]),
                            ),
                      error: (error, _) => Center(child: Text(error.toString())),
                      loading: () => const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.0),
                          child: CircularProgressIndicator(color: kPrimaryRed),
                        ),
                      ),
                    ),
                    SizedBox(height: R.hp(12.0)), // bottom padding for floating nav
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: R.wp(4.0), vertical: R.hp(1.5)),
      padding: EdgeInsets.symmetric(horizontal: R.wp(4.0), vertical: R.hp(1.2)),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: kPrimaryRed, size: R.wp(5.5)),
          SizedBox(width: R.wp(2.5)),
          Expanded(
            child: Text(
              'Search for biryani, pizza, dosa...',
              style: TextStyle(
                color: kMutedText,
                fontSize: R.sp(3.5),
              ),
            ),
          ),
          Icon(Icons.mic, color: kPrimaryRed, size: R.wp(5.5)),
        ],
      ),
    );
  }



  Widget _buildFoodCategoryScroller() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: R.wp(5.0), vertical: R.hp(1.0)),
          child: Text(
            "What's on your mind?",
            style: TextStyle(
              fontSize: R.sp(4.2),
              fontWeight: FontWeight.w800,
              color: kDarkText,
            ),
          ),
        ),
        SizedBox(
          height: R.hp(13.5),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: R.wp(3.0)),
            itemCount: categoryItems.length,
            itemBuilder: (context, index) {
              final item = categoryItems[index];
              return GestureDetector(
                onTap: () =>
                    context.go('/category/${item['name']!.toLowerCase()}'),
                child: Padding(
                padding: EdgeInsets.symmetric(horizontal: R.wp(2.0)),
                child: Column(
                  children: [
                    Container(
                      width: 75,
                      height: 75,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(37.5),
                        child: Image.network(
                          item['image']!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.restaurant, color: kPrimaryRed, size: 30),
                          ),
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: Colors.grey.shade100,
                              child: const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: kPrimaryRed),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: R.hp(0.8)),
                    Text(
                      item['name']!,
                      style: TextStyle(
                        fontSize: R.sp(3.2),
                        fontWeight: FontWeight.w600,
                        color: kDarkText,
                      ),
                    ),
                  ],
                ),
              ),
            ); // end GestureDetector
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: R.hp(5.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: R.wp(4.0)),
        itemCount: filterChips.length,
        itemBuilder: (context, index) {
          final isSelected = selectedFilter == filterChips[index];
          return GestureDetector(
            onTap: () => setState(() => selectedFilter = filterChips[index]),
            child: Container(
              margin: EdgeInsets.only(right: R.wp(2.0)),
              padding: EdgeInsets.symmetric(horizontal: R.wp(4.0), vertical: R.hp(0.8)),
              decoration: BoxDecoration(
                color: isSelected ? kPrimaryRed : kWhite,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: isSelected ? kPrimaryRed : Colors.grey.shade300,
                  width: 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: kPrimaryRed.withOpacity(0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                filterChips[index],
                style: TextStyle(
                  color: isSelected ? kWhite : kDarkText,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: R.sp(3.3),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMockRestaurantCard(RestaurantModel restaurant) {
    final meta = mockRestaurantMetadata[restaurant.id] ?? const MockRestaurantMeta(offer: 'Offers near you', priceForOne: 200);
    return GestureDetector(
      onTap: () {
        context.go('/restaurant/${restaurant.id}/menu', extra: restaurant);
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: R.wp(4.0), vertical: R.hp(1.0)),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade100, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: R.hp(16.0),
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: Image.network(
                      restaurant.restaurantImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Icon(Icons.restaurant, color: kPrimaryRed, size: 40),
                        ),
                      ),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey.shade100,
                          child: const Center(
                            child: CircularProgressIndicator(color: kPrimaryRed),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black.withOpacity(0.4)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: R.wp(3.0),
                  bottom: R.hp(1.0),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: R.wp(2.5), vertical: R.hp(0.5)),
                    decoration: BoxDecoration(
                      color: kPrimaryRed,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      meta.offer,
                      style: TextStyle(
                        color: kWhite,
                        fontSize: R.sp(3.0),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: R.wp(4.0), vertical: R.hp(1.2)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.shopName,
                          style: TextStyle(
                            fontSize: R.sp(4.2),
                            fontWeight: FontWeight.w800,
                            color: kDarkText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: R.wp(2.0), vertical: R.hp(0.4)),
                        decoration: BoxDecoration(
                          color: const Color(0xFF24963F),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              restaurant.rating.toStringAsFixed(1),
                              style: TextStyle(
                                color: kWhite,
                                fontSize: R.sp(3.0),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: R.wp(0.5)),
                            Icon(Icons.star, color: kWhite, size: R.wp(3.0)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: R.hp(0.5)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.cuisineType,
                          style: TextStyle(
                            fontSize: R.sp(3.2),
                            color: kMutedText,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '₹${meta.priceForOne} for one',
                        style: TextStyle(
                          fontSize: R.sp(3.2),
                          color: kMutedText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: R.hp(0.8)),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  SizedBox(height: R.hp(0.8)),
                  Row(
                    children: [
                      Icon(Icons.access_time_filled, color: kPrimaryRed.withOpacity(0.8), size: R.wp(4.0)),
                      SizedBox(width: R.wp(1.0)),
                      Text(
                        '${restaurant.avgDeliveryTime} mins delivery',
                        style: TextStyle(
                          fontSize: R.sp(3.0),
                          color: kMutedText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActualRestaurantCard(RestaurantModel restaurant) {
    final imageUrl = _getRealisticRestaurantImage(restaurant);
    final hash = restaurant.id.hashCode;
    final List<String> offers = ['20% OFF', 'Flat ₹100 OFF', 'Buy 1 Get 1', '10% OFF', '15% OFF'];
    final String offer = offers[hash.abs() % offers.length];

    return GestureDetector(
      onTap: () => context.go('/restaurant/${restaurant.id}/menu', extra: restaurant),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: R.wp(4.0), vertical: R.hp(1.0)),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade100, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: R.hp(16.0),
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Icon(Icons.restaurant, color: kPrimaryRed, size: 40),
                        ),
                      ),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey.shade100,
                          child: const Center(
                            child: CircularProgressIndicator(color: kPrimaryRed),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black.withOpacity(0.4)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: R.wp(3.0),
                  bottom: R.hp(1.0),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: R.wp(2.5), vertical: R.hp(0.5)),
                    decoration: BoxDecoration(
                      color: kPrimaryRed,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      offer,
                      style: TextStyle(
                        color: kWhite,
                        fontSize: R.sp(3.0),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: R.wp(3.0),
                  top: R.hp(1.0),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: R.wp(2.0), vertical: R.hp(0.3)),
                    decoration: BoxDecoration(
                      color: restaurant.isOpen ? Colors.green.shade600 : Colors.red.shade600,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      restaurant.isOpen ? 'Open' : 'Closed',
                      style: TextStyle(
                        color: kWhite,
                        fontSize: R.sp(2.8),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: R.wp(4.0), vertical: R.hp(1.2)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.shopName,
                          style: TextStyle(
                            fontSize: R.sp(4.2),
                            fontWeight: FontWeight.w800,
                            color: kDarkText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: R.wp(2.0), vertical: R.hp(0.4)),
                        decoration: BoxDecoration(
                          color: const Color(0xFF24963F),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              restaurant.rating.toStringAsFixed(1),
                              style: TextStyle(
                                color: kWhite,
                                fontSize: R.sp(3.0),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: R.wp(0.5)),
                            Icon(Icons.star, color: kWhite, size: R.wp(3.0)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: R.hp(0.5)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.cuisineType,
                          style: TextStyle(
                            fontSize: R.sp(3.2),
                            color: kMutedText,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '₹200 for one',
                        style: TextStyle(
                          fontSize: R.sp(3.2),
                          color: kMutedText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: R.hp(0.8)),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  SizedBox(height: R.hp(0.8)),
                  Row(
                    children: [
                      Icon(Icons.access_time_filled, color: kPrimaryRed.withOpacity(0.8), size: R.wp(4.0)),
                      SizedBox(width: R.wp(1.0)),
                      Text(
                        '${restaurant.avgDeliveryTime} mins delivery',
                        style: TextStyle(
                          fontSize: R.sp(3.0),
                          color: kMutedText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PromoBannerData {
  final int id;
  final String title;
  final String subtitle;
  final String cta;
  final int durationMs;
  final String imageUrl;
  final Gradient gradient;
  final bool isCtaRed;
  final String targetCategory;

  const PromoBannerData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.durationMs,
    required this.imageUrl,
    required this.gradient,
    required this.isCtaRed,
    required this.targetCategory,
  });
}

class PromoCarousel extends StatefulWidget {
  const PromoCarousel({super.key});

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  final PageController _pageController = PageController();
  int _activeIndex = 0;
  Timer? _timer;

  final List<PromoBannerData> promoBanners = [
    PromoBannerData(
      id: 1,
      title: "Flat 50% OFF",
      subtitle: "Hot biryani and meals near you",
      cta: "Order Now",
      durationMs: 6000,
      imageUrl: "https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?q=80&w=600&auto=format&fit=crop",
      isCtaRed: false,
      targetCategory: 'biryani',
      gradient: LinearGradient(
        colors: [
          const Color(0xFFEF3F2F).withOpacity(0.9),
          const Color(0xFF0F0F0F).withOpacity(0.8),
          Colors.transparent,
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    ),
    PromoBannerData(
      id: 2,
      title: "Buy 1 Get 1",
      subtitle: "Cheesy pizzas delivered hot",
      cta: "Grab Deal",
      durationMs: 4000,
      imageUrl: "https://images.unsplash.com/photo-1513104890138-7c749659a591?q=80&w=600&auto=format&fit=crop",
      isCtaRed: false,
      targetCategory: 'pizza',
      gradient: LinearGradient(
        colors: [
          const Color(0xFF0F0F0F).withOpacity(0.95),
          const Color(0xFFEF3F2F).withOpacity(0.7),
          Colors.transparent,
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    ),
    PromoBannerData(
      id: 3,
      title: "Breakfast Deals",
      subtitle: "Fresh dosa, idli and coffee",
      cta: "Explore",
      durationMs: 2000,
      imageUrl: "https://images.unsplash.com/photo-1668236543090-82eba5ee5976?q=80&w=600&auto=format&fit=crop",
      isCtaRed: true,
      targetCategory: 'dosa',
      gradient: LinearGradient(
        colors: [
          const Color(0xFF0F0F0F).withOpacity(0.9),
          const Color(0xFFEF3F2F).withOpacity(0.65),
          const Color(0xFF0F0F0F).withOpacity(0.3),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    final currentBanner = promoBanners[_activeIndex];
    _timer = Timer(Duration(milliseconds: currentBanner.durationMs), () {
      if (!mounted) return;
      final nextIndex = (_activeIndex + 1) % promoBanners.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: R.wp(4.0), vertical: R.hp(1.0)),
      height: 180.0,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: promoBanners.length,
              onPageChanged: (index) {
                setState(() {
                  _activeIndex = index;
                });
                _startTimer();
              },
              itemBuilder: (context, index) {
                final banner = promoBanners[index];
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      banner.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFF0F0F0F),
                        child: const Center(
                          child: Icon(Icons.restaurant, color: Color(0xFFEF3F2F), size: 48),
                        ),
                      ),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: const Color(0xFF0F0F0F),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFEF3F2F),
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: banner.gradient,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: R.wp(5.0), vertical: R.hp(2.0)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.6),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFEF3F2F).withOpacity(0.5), width: 1),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'BiteX99.in',
                                        style: TextStyle(
                                          color: Color(0xFFEF3F2F),
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Select',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  banner.title,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: R.sp(5.2),
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.5),
                                        blurRadius: 4,
                                        offset: const Offset(1, 1),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  banner.subtitle,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: R.sp(3.5),
                                    fontWeight: FontWeight.w500,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.5),
                                        blurRadius: 4,
                                        offset: const Offset(1, 1),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () => context.go('/category/${banner.targetCategory}'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: banner.isCtaRed ? const Color(0xFFEF3F2F) : Colors.white,
                                    foregroundColor: banner.isCtaRed ? Colors.white : const Color(0xFFEF3F2F),
                                    elevation: 3,
                                    padding: EdgeInsets.symmetric(horizontal: R.wp(5.0)),
                                    minimumSize: Size(R.wp(28.0), R.hp(3.8)),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(100),
                                    ),
                                  ),
                                  child: Text(
                                    banner.cta,
                                    style: TextStyle(
                                      fontSize: R.sp(3.4),
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 40),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  promoBanners.length,
                  (index) => GestureDetector(
                    onTap: () {
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4.0),
                      width: _activeIndex == index ? 10.0 : 8.0,
                      height: _activeIndex == index ? 10.0 : 8.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _activeIndex == index
                            ? const Color(0xFFEF3F2F)
                            : Colors.white.withOpacity(0.5),
                        border: Border.all(
                          color: _activeIndex == index
                              ? Colors.transparent
                              : Colors.black.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
