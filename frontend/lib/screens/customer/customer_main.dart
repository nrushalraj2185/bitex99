import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'customer_home.dart';
import '../onboarding/login_screen.dart';
import '../../core/token_storage.dart';
import '../../providers/user_provider.dart';
import '../../utils/responsive.dart';

class CustomerMain extends StatefulWidget {
  const CustomerMain({super.key});

  @override
  State<CustomerMain> createState() => _CustomerMainState();
}

class _CustomerMainState extends State<CustomerMain> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const CustomerHome(),
      const _EmptyCartPlaceholder(),
      const _EmptyOrdersPlaceholder(),
      _ProfileScreen(onLogout: _goToLogin),
    ];
  }

  Future<void> _goToLogin() async {
    await TokenStorage.clearAll();
    if (!mounted) return;
    context.read<UserProvider>().logout();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    R.init(context);
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
          return;
        }
        _goToLogin();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SizedBox(
            height: R.hp(9.0),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              iconSize: R.wp(6.5),
              selectedItemColor: const Color(0xFFE23744),
              unselectedItemColor: const Color(0xFF777777),
              backgroundColor: Colors.white,
              elevation: 0,
              selectedFontSize: R.sp(3.0),
              unselectedFontSize: R.sp(3.0),
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_cart_outlined),
                  activeIcon: Icon(Icons.shopping_cart),
                  label: 'Cart',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long_outlined),
                  activeIcon: Icon(Icons.receipt_long),
                  label: 'Orders',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyCartPlaceholder extends StatelessWidget {
  const _EmptyCartPlaceholder();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Your cart is empty', style: TextStyle(fontSize: 18, color: Colors.grey)),
            SizedBox(height: 8),
            Text('Browse restaurants and add items', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _EmptyOrdersPlaceholder extends StatelessWidget {
  const _EmptyOrdersPlaceholder();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No active orders', style: TextStyle(fontSize: 18, color: Colors.grey)),
            SizedBox(height: 8),
            Text('Place an order to track it here', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _ProfileScreen extends StatelessWidget {
  final VoidCallback onLogout;
  const _ProfileScreen({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final String name = userProvider.name.isNotEmpty ? userProvider.name : 'Foodie User';
    final String phone = userProvider.phone.isNotEmpty ? userProvider.phone : '+91 98765 43210';
    final String town = userProvider.town.isNotEmpty ? userProvider.town : 'KR Nagar';
    final String initials = name.trim().split(' ').where((s) => s.isNotEmpty).map((s) => s[0].toUpperCase()).take(2).join();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: R.hp(6.0),
                bottom: R.hp(4.0),
                left: R.wp(5.0),
                right: R.wp(5.0),
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF0F0F0F),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: R.wp(10.0),
                    backgroundColor: const Color(0xFFE23744),
                    child: Text(
                      initials.isNotEmpty ? initials : 'B',
                      style: TextStyle(
                        fontSize: R.sp(6.0),
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: R.hp(1.5)),
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: R.sp(5.0),
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: R.hp(0.5)),
                  Text(
                    phone,
                    style: TextStyle(
                      fontSize: R.sp(3.5),
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: R.hp(2.0)),
            
            // Profile Options List
            Padding(
              padding: EdgeInsets.symmetric(horizontal: R.wp(4.0)),
              child: Column(
                children: [
                  _buildOptionTile(
                    icon: Icons.location_on_outlined,
                    title: 'My Addresses',
                    subtitle: 'Saved delivery locations: $town',
                  ),
                  _buildOptionTile(
                    icon: Icons.payment_outlined,
                    title: 'Payments & Refunds',
                    subtitle: 'Manage cards, UPI, and refunds',
                  ),
                  _buildOptionTile(
                    icon: Icons.notifications_none_outlined,
                    title: 'Notifications',
                    subtitle: 'Manage alert preferences',
                  ),
                  _buildOptionTile(
                    icon: Icons.support_agent_outlined,
                    title: 'Help & Support',
                    subtitle: '24/7 customer service chat',
                  ),
                  _buildOptionTile(
                    icon: Icons.info_outline,
                    title: 'About BiteX99',
                    subtitle: 'v1.0.0 (Gen-Z Premium Edition)',
                  ),
                  
                  SizedBox(height: R.hp(3.0)),
                  
                  // Logout Button
                  ElevatedButton(
                    onPressed: onLogout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEF3F2F),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: R.hp(1.8)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout, size: R.wp(5.0)),
                        SizedBox(width: R.wp(2.0)),
                        Text(
                          'Log Out',
                          style: TextStyle(
                            fontSize: R.sp(4.0),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: R.hp(12.0)), // padding so it's not cut off by bottom navigation
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFE23744).withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFFE23744), size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F1F1F),
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFF777777),
            fontSize: 11,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
        onTap: () {},
      ),
    );
  }
}

