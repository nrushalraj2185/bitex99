import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'restaurant_dashboard.dart';
import 'menu_management.dart';
import '../onboarding/login_screen.dart';
import '../../core/token_storage.dart';
import '../../providers/user_provider.dart';
import '../../utils/responsive.dart';

class RestaurantMain extends StatefulWidget {
  final int initialIndex;
  const RestaurantMain({super.key, this.initialIndex = 0});

  @override
  State<RestaurantMain> createState() => _RestaurantMainState();
}

class _RestaurantMainState extends State<RestaurantMain> {
  late int _currentIndex = widget.initialIndex;
  final List<Widget> _screens = [
    const RestaurantDashboard(),
    const MenuManagement(),
  ];

  Future<void> _goToLogin() async {
    await TokenStorage.clearAll();
    if (!mounted) return;
    context.read<UserProvider>().logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen(town: '')),
      (_) => false,
    );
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
        body: Stack(
          children: [
            IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),
            Positioned(
              left: R.wp(4.0),
              right: R.wp(4.0),
              bottom: R.hp(2.5),
              child: Container(
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(color: const Color(0xFFF3F3F3), width: 1.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(0, Icons.dashboard_outlined, Icons.dashboard, 'Dashboard'),
                    _buildNavItem(1, Icons.menu_book_outlined, Icons.menu_book, 'Menu'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData solidIcon, String label) {
    final active = _currentIndex == index;
    final color = active ? const Color(0xFFEF3F2F) : const Color(0xFF777777);
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(active ? solidIcon : outlineIcon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
