import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/restaurants.dart';
import '../../models/models.dart';
import '../../providers/cart_provider.dart';
import '../../utils/responsive.dart';
import '../../widgets/floating_nav_bar.dart';
import '../../widgets/global_cart_bar.dart';

// ─── Per-category display metadata ───────────────────────────────────────────
const Map<String, Map<String, String>> _categoryMeta = {
  'biryani': {
    'title': 'Biryani near you',
    'image': 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?q=80&w=800&auto=format&fit=crop',
  },
  'pizza': {
    'title': 'Pizza near you',
    'image': 'https://images.unsplash.com/photo-1513104890138-7c749659a591?q=80&w=800&auto=format&fit=crop',
  },
  'burger': {
    'title': 'Burgers near you',
    'image': 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?q=80&w=800&auto=format&fit=crop',
  },
  'dosa': {
    'title': 'Dosa near you',
    'image': 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?q=80&w=800&auto=format&fit=crop',
  },
  'rolls': {
    'title': 'Rolls near you',
    'image': 'https://images.unsplash.com/photo-1626700051175-6518c4793f4f?q=80&w=800&auto=format&fit=crop',
  },
  'chinese': {
    'title': 'Chinese near you',
    'image': 'https://images.unsplash.com/photo-1585032226651-759b368d7246?q=80&w=800&auto=format&fit=crop',
  },
  'cakes': {
    'title': 'Cakes & Desserts',
    'image': 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?q=80&w=800&auto=format&fit=crop',
  },
  'juice': {
    'title': 'Juices & Beverages',
    'image': 'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?q=80&w=800&auto=format&fit=crop',
  },
};

// ─── Helper model ─────────────────────────────────────────────────────────────
class _CategoryMenuItem {
  final MenuItemModel item;
  final RestaurantModel restaurant;
  const _CategoryMenuItem({required this.item, required this.restaurant});
}

// ─── CategoryPage ─────────────────────────────────────────────────────────────
class CategoryPage extends ConsumerWidget {
  final String category;
  const CategoryPage({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    R.init(context);
    final slug = category.toLowerCase();
    final meta = _categoryMeta[slug] ?? {
      'title': '${slug[0].toUpperCase()}${slug.substring(1)} near you',
      'image': '',
    };
    final cart = ref.watch(cartProvider).valueOrNull ?? CartState.empty;

    // Filter restaurants that match this category
    final filteredRestaurants = mockRestaurantsList.where((r) {
      return (restaurantTags[r.id] ?? []).contains(slug);
    }).toList();

    // Collect menu items (core + extra) across all restaurants that match
    final filteredItems = <_CategoryMenuItem>[];
    for (final r in mockRestaurantsList) {
      for (final item in getFullMenu(r.id)) {
        if ((menuItemTags[item.id] ?? []).contains(slug)) {
          filteredItems.add(_CategoryMenuItem(item: item, restaurant: r));
        }
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ── Collapsing Hero Header ─────────────────────────────────────
              SliverAppBar(
                pinned: true,
                expandedHeight: 160,
                backgroundColor: const Color(0xFF0F0F0F),
                leading: GestureDetector(
                  onTap: () => context.go('/home/restaurants'),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.arrow_back, color: Colors.white, size: 18),
                    ),
                  ),
                ),
                title: Text(
                  meta['title']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (meta['image']!.isNotEmpty)
                        Image.network(
                          meta['image']!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Container(color: const Color(0xFF0F0F0F)),
                        ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.65),
                              Colors.black.withOpacity(0.3),
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Restaurants section ────────────────────────────────────────
              if (filteredRestaurants.isNotEmpty) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Restaurants',
                      style: TextStyle(
                        fontSize: R.sp(4.5),
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1F1F1F),
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) =>
                        _RestaurantCard(restaurant: filteredRestaurants[i]),
                    childCount: filteredRestaurants.length,
                  ),
                ),
              ],

              // ── Dishes section ────────────────────────────────────────────
              if (filteredItems.isNotEmpty) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Popular Dishes',
                      style: TextStyle(
                        fontSize: R.sp(4.5),
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1F1F1F),
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _MenuItemCard(
                      entry: filteredItems[i],
                      cart: cart,
                      ref: ref,
                    ),
                    childCount: filteredItems.length,
                  ),
                ),
              ],

              // ── Empty state ───────────────────────────────────────────────
              if (filteredRestaurants.isEmpty && filteredItems.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded,
                            size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          'Nothing found in this category',
                          style: TextStyle(
                              color: Colors.grey.shade400, fontSize: 15),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () => context.go('/home/restaurants'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF3F2F),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Go Back Home',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                ),

              const SliverPadding(padding: EdgeInsets.only(bottom: 110)),
            ],
          ),

          // ── Floating GlobalCartBar ─────────────────────────────────────────
          const Positioned(
            bottom: 96,
            left: 16,
            right: 16,
            child: GlobalCartBar(),
          ),

          // ── Floating bottom nav ────────────────────────────────────────────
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
}

// ─── Restaurant card ─────────────────────────────────────────────────────────
class _RestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  const _RestaurantCard({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    final meta = mockRestaurantMetadata[restaurant.id] ??
        const MockRestaurantMeta(offer: 'Offers available', priceForOne: 200);
    final imageUrl = restaurant.restaurantImageUrl.isNotEmpty
        ? restaurant.restaurantImageUrl
        : 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?q=80&w=600&auto=format&fit=crop';

    return GestureDetector(
      onTap: () => context.go(
        '/restaurant/${restaurant.id}/menu',
        extra: restaurant,
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover image
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  child: Image.network(
                    imageUrl,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 150,
                      color: Colors.grey.shade200,
                      child: const Center(
                          child: Icon(Icons.restaurant,
                              color: Colors.grey, size: 40)),
                    ),
                  ),
                ),
                // Gradient overlay
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.35),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                ),
                // Offer badge
                Positioned(
                  bottom: 10,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF3F2F),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      meta.offer,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.shopName,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: Color(0xFF1F1F1F)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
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
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.star,
                                color: Colors.white, size: 10),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    restaurant.cuisineType,
                    style: TextStyle(
                        color: Colors.grey.shade500, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.access_time_filled,
                          color:
                              const Color(0xFFEF3F2F).withOpacity(0.8),
                          size: 13),
                      const SizedBox(width: 4),
                      Text(
                        '${restaurant.avgDeliveryTime} mins',
                        style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 11,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '₹${meta.priceForOne} for one',
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 11),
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

// ─── Menu item card ───────────────────────────────────────────────────────────
class _MenuItemCard extends StatelessWidget {
  final _CategoryMenuItem entry;
  final CartState cart;
  final WidgetRef ref;

  const _MenuItemCard({
    required this.entry,
    required this.cart,
    required this.ref,
  });

  int get _count => cart.items
      .where((c) => c.menuItemId == entry.item.id)
      .fold<int>(0, (s, c) => s + c.quantity);

  @override
  Widget build(BuildContext context) {
    final item = entry.item;
    final restaurant = entry.restaurant;
    final count = _count;
    final imageUrl = item.imageUrl.isNotEmpty
        ? item.imageUrl
        : 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=300&auto=format&fit=crop';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 3)),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: text info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Veg/non-veg + bestseller row
                Row(
                  children: [
                    _VegDot(isVeg: item.isVeg),
                    if (item.isSpecial) ...[
                      const SizedBox(width: 6),
                      _BestsellerBadge(),
                    ],
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  item.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Color(0xFF1F1F1F)),
                ),
                const SizedBox(height: 2),
                Text(
                  'from ${restaurant.shopName}',
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade400,
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 5),
                Text(
                  '₹${item.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1F1F1F)),
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    item.description,
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                        height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Right: image + add button
          Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrl,
                  width: 95,
                  height: 95,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 95,
                    height: 95,
                    color: Colors.grey.shade100,
                    child: const Icon(Icons.fastfood,
                        color: Colors.grey, size: 30),
                  ),
                ),
              ),
              Positioned(
                bottom: -14,
                child: _AddButton(
                  count: count,
                  onAdd: () async {
                    try {
                      await ref
                          .read(cartProvider.notifier)
                          .addItem(item.id, 1);
                    } catch (_) {}
                  },
                  onDecrement: () => ref
                      .read(cartProvider.notifier)
                      .updateQuantity(item.id, count - 1),
                  onIncrement: () => ref
                      .read(cartProvider.notifier)
                      .updateQuantity(item.id, count + 1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Shared sub-widgets ───────────────────────────────────────────────────────
class _VegDot extends StatelessWidget {
  final bool isVeg;
  const _VegDot({required this.isVeg});

  @override
  Widget build(BuildContext context) {
    final color = isVeg ? Colors.green.shade600 : Colors.red.shade600;
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(3),
      ),
      padding: const EdgeInsets.all(2.5),
      child: Container(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

class _BestsellerBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.5)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, size: 9, color: Color(0xFFD4AF37)),
          SizedBox(width: 2),
          Text(
            'Bestseller',
            style: TextStyle(
                fontSize: 9,
                color: Color(0xFF8A6D00),
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final int count;
  final VoidCallback onAdd;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _AddButton({
    required this.count,
    required this.onAdd,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 82,
      height: 30,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEF3F2F), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 4,
              offset: const Offset(0, 2)),
        ],
      ),
      child: count == 0
          ? InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(8),
              child: const Center(
                child: Text(
                  'ADD',
                  style: TextStyle(
                    color: Color(0xFFEF3F2F),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: onDecrement,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.remove,
                        size: 14, color: Color(0xFFEF3F2F)),
                  ),
                ),
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Color(0xFFEF3F2F),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                GestureDetector(
                  onTap: onIncrement,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.add,
                        size: 14, color: Color(0xFFEF3F2F)),
                  ),
                ),
              ],
            ),
    );
  }
}
