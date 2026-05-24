import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/local_storage.dart';
import 'core/navigation.dart';
import 'models/models.dart';
import 'providers/auth_provider.dart';
import 'providers/orders_provider.dart';
import 'providers/restaurants_provider.dart';
import 'services/restaurant_service.dart';


import 'screens/admin/admin_panel.dart';
import 'screens/agent/delivery_dashboard_page.dart';
import 'screens/customer/cart_screen.dart';
import 'screens/customer/category_page.dart';
import 'screens/customer/customer_home.dart';
import 'screens/customer/order_tracking.dart';
import 'screens/customer/restaurant_detail.dart';
import 'screens/onboarding/login_screen.dart';
import 'screens/onboarding/notification_onboarding_screen.dart';
import 'screens/onboarding/splash_screen.dart';
import 'screens/restaurant/restaurant_main.dart';
import 'screens/restaurant/restaurant_partner_page.dart';
import 'screens/restaurant/restaurant_waiting_screen.dart';

import 'widgets/global_cart_bar.dart';
import 'widgets/floating_nav_bar.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: _RouterRefresh(ref),
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final user = auth.valueOrNull;
      final path = state.uri.path;
      final isLoading = auth.isLoading && user == null;
      if (isLoading) return null;
      if (path == '/splash') return null;
      if (path.startsWith('/home') ||
          path.startsWith('/delivery') ||
          path.startsWith('/category') ||
          path.startsWith('/restaurant') ||
          path == '/checkout' ||
          path.startsWith('/order') ||
          path.startsWith('/addresses')) {
        if (user == null) return '/login';
      }
      if (user?.role == 'agent' && path.startsWith('/home')) {
        return '/delivery';
      }
      if (path.startsWith('/delivery') && user != null && user.role != 'agent') {
        if (user.role == 'restaurant') return '/restaurant-admin';
        if (user.role == 'admin') return '/admin';
        return '/home/restaurants';
      }
      if (path == '/admin' && user?.role != 'admin') {
        return '/home/restaurants';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen(town: '')),
      GoRoute(
        path: '/notifications-onboarding',
        builder: (_, __) => const NotificationOnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _CustomerShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/restaurants',
                builder: (context, state) => const CustomerHome(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/cart',
                builder: (context, state) => const CartScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/orders',
                builder: (context, state) => const _OrdersTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home/profile',
                builder: (context, state) => const _ProfileTab(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/restaurant/:id',
        builder: (_, state) {
          final id = state.pathParameters['id'] ?? '';
          final restaurant = state.extra is RestaurantModel ? state.extra as RestaurantModel : null;
          return RestaurantDetail(restaurantId: id, restaurant: restaurant);
        },
      ),
      GoRoute(
        path: '/restaurant/:id/menu',
        builder: (_, state) {
          final id = state.pathParameters['id'] ?? '';
          final restaurant = state.extra is RestaurantModel ? state.extra as RestaurantModel : null;
          return RestaurantDetail(restaurantId: id, restaurant: restaurant);
        },
      ),
      GoRoute(
        path: '/category/:name',
        builder: (_, state) {
          final name = state.pathParameters['name'] ?? '';
          return CategoryPage(category: name);
        },
      ),
      GoRoute(path: '/checkout', redirect: (_, __) => '/home/cart'),
      GoRoute(
        path: '/order/:id/tracking',
        builder: (_, state) => OrderTracking(orderId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/addresses', builder: (_, __) => const CartScreen()),
      GoRoute(path: '/address/pick', builder: (_, __) => const CartScreen()),
      GoRoute(path: '/admin', builder: (_, __) => const AdminPanel()),
      GoRoute(path: '/delivery', builder: (_, __) => const DeliveryDashboardPage()),
      GoRoute(path: '/restaurant-admin', builder: (_, __) => const _RestaurantGate()),
    ],
  );
});

class _RestaurantGate extends ConsumerStatefulWidget {
  const _RestaurantGate();

  @override
  ConsumerState<_RestaurantGate> createState() => _RestaurantGateState();
}

class _RestaurantGateState extends ConsumerState<_RestaurantGate> {
  Future<RestaurantModel?>? _restaurantFuture;
  String? _phone;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).valueOrNull;
    if (user == null) {
      return const LoginScreen(town: '');
    }
    if (_restaurantFuture == null || _phone != user.phone) {
      _phone = user.phone;
      _restaurantFuture = RestaurantService().getRestaurantById(user.phone);
    }
    return FutureBuilder<RestaurantModel?>(
      future: _restaurantFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError || snapshot.data == null) {
          return const RestaurantPartnerPage();
        }
        final restaurant = snapshot.data!;
        if (restaurant.status == 'active') {
          return const RestaurantMain();
        }
        return RestaurantWaitingScreen(restaurant: restaurant);
      },
    );
  }
}

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}

class _CustomerShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const _CustomerShell({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final hideCart = navigationShell.currentIndex == 1;
    return Scaffold(
      body: Stack(
        children: [
          navigationShell,
          // Global cart bar floats above the nav pill
          if (!hideCart)
            const Positioned(
              bottom: 96,
              left: 16,
              right: 16,
              child: GlobalCartBar(),
            ),
          // Floating pill bottom nav
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: FloatingNavBar(currentIndex: navigationShell.currentIndex),
          ),
        ],
      ),
    );
  }
}

class _OrdersTab extends ConsumerWidget {
  const _OrdersTab();

  Future<void> _cancelOrder(
    BuildContext context,
    WidgetRef ref,
    OrderModel order,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel order?'),
        content: const Text('You can cancel until preparation starts.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref
          .read(ordersProvider.notifier)
          .cancelOrder(order.id, 'Cancelled by customer');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order cancelled')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: orders.when(
        data: (items) => items.isEmpty
            ? const Center(child: Text('No orders yet'))
            : RefreshIndicator(
                onRefresh: () => ref.read(ordersProvider.notifier).refreshOrders(),
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final order = items[index];
                    final canCancel = order.status == 'received' ||
                        order.status == 'confirmed';
                    return ListTile(
                      title: Text('Order #${order.id.substring(0, 6)}'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(order.status),
                          if (canCancel)
                            TextButton(
                              onPressed: () => _cancelOrder(context, ref, order),
                              child: const Text('Cancel order'),
                            ),
                        ],
                      ),
                      trailing: Text('₹${order.totalAmount.toStringAsFixed(0)}'),
                      onTap: () => context.go('/order/${order.id}/tracking'),
                    );
                  },
                ),
              ),
        error: (error, _) => Center(child: Text(error.toString())),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _ProfileTab extends ConsumerWidget {
  const _ProfileTab();

  String _getInitials(String? name) {
    if (name == null || name.isEmpty) return 'B';
    return name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).valueOrNull;
    final initials = _getInitials(user?.name);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top profile hero section
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 90),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF090909), Color(0xFF1C1C1C), Color(0xFF3A0B0B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(34),
                      bottomRight: Radius.circular(34),
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Blobs
                      Positioned(
                        right: -30,
                        top: -30,
                        child: Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFEF3F2F).withOpacity(0.35),
                          ),
                        ),
                      ),
                      Positioned(
                        left: -40,
                        bottom: -40,
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.06),
                          ),
                        ),
                      ),
                      // Hero Content
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Profile',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Manage your BiteX99.in account',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.72),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Overlapping User card
                Positioned(
                  bottom: -40,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 38,
                          offset: const Offset(0, 16),
                        ),
                      ],
                      border: Border.all(color: Colors.black.withOpacity(0.02)),
                    ),
                    child: Row(
                      children: [
                        // Avatar
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFEF3F2F), Color(0xFFB91515)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFEF3F2F).withOpacity(0.28),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        // User Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                user?.name ?? 'BiteX99 User',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF151515),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.phone ?? '',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF777777),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF3F2F).withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  user?.town ?? 'Town',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFEF3F2F),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Edit icon decoration
                        const Icon(Icons.chevron_right, color: Color(0xFF888888)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 58), // spacer for the overlapping card

            // Quick actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: _buildQuickCard(
                      icon: Icons.shopping_bag,
                      title: 'Orders',
                      subtitle: 'Track food',
                      onTap: () => context.go('/home/orders'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickCard(
                      icon: Icons.favorite,
                      title: 'Saved',
                      subtitle: 'Favorites',
                      onTap: () => context.go('/addresses'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildQuickCard(
                      icon: Icons.local_offer,
                      title: 'Offers',
                      subtitle: 'Deals',
                      onTap: () => context.go('/home/restaurants'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Settings list card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 32,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildSettingsRow(
                      icon: Icons.person,
                      title: 'Personal Information',
                      subtitle: 'Name and phone number',
                      onTap: () {},
                    ),
                    const Divider(height: 1, color: Color(0xFFF0F0F0)),
                    _buildSettingsRow(
                      icon: Icons.location_on,
                      title: 'Delivery Addresses',
                      subtitle: 'Manage saved locations',
                      onTap: () => context.go('/addresses'),
                    ),
                    const Divider(height: 1, color: Color(0xFFF0F0F0)),
                    _buildSettingsRow(
                      icon: Icons.payment,
                      title: 'Payment Methods',
                      subtitle: 'UPI, cards and wallets',
                      onTap: () {},
                    ),
                    const Divider(height: 1, color: Color(0xFFF0F0F0)),
                    _buildSettingsRow(
                      icon: Icons.notifications,
                      title: 'Notifications',
                      subtitle: 'Offers and order updates',
                      onTap: () {},
                    ),
                    const Divider(height: 1, color: Color(0xFFF0F0F0)),
                    _buildSettingsRow(
                      icon: Icons.help_outline,
                      title: 'Help & Support',
                      subtitle: 'FAQs and customer care',
                      onTap: () {},
                    ),
                    _buildSettingsRow(
                      icon: Icons.refresh,
                      title: 'Reset Local Data',
                      subtitle: 'Clear all cached data for debugging',
                      onTap: () async {
                        await LocalStorage.clearAll();
                        // Refresh providers after clearing data
                        ref.read(restaurantsProvider.notifier).refreshRestaurants();
                        ref.read(ordersProvider.notifier).refreshOrders();
                        ScaffoldMessenger.of(rootNavigatorKey.currentContext!).showSnackBar(
                          const SnackBar(content: Text('Local data reset.')),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Logout button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Material(
                color: const Color(0xFFEF3F2F).withOpacity(0.08),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  onTap: () async {
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) context.go('/login');
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 54,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFEF3F2F).withOpacity(0.22)),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.logout, color: Color(0xFFEF3F2F)),
                        SizedBox(width: 10),
                        Text(
                          'Logout',
                          style: TextStyle(
                            color: Color(0xFFEF3F2F),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 120), // padding to clear bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildQuickCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          height: 96,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.black.withOpacity(0.02)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFFEF3F2F), size: 24),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF151515),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF888888),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFEF3F2F), size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF151515),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF888888),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF888888), size: 20),
          ],
        ),
      ),
    );
  }
}
