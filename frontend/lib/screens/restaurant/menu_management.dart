import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive.dart';
import '../../providers/user_provider.dart';
import '../../services/menu_service.dart';
import '../../services/upload_service.dart';
import '../../models/models.dart';
import 'restaurant_main.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:flutter/services.dart';

class MenuManagement extends StatefulWidget {
  final bool isStandalone;
  const MenuManagement({super.key, this.isStandalone = false});

  @override
  State<MenuManagement> createState() => _MenuManagementState();
}

class _MenuManagementState extends State<MenuManagement> {
  List<MenuItemModel> _menuItems = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMenu();
    });
  }

  Future<void> _loadMenu() async {
    try {
      final userProv = Provider.of<UserProvider>(context, listen: false);
      final restaurantId = userProv.phone;
      final menu = await MenuService().getMenuForRestaurant(restaurantId);
      if (mounted) {
        setState(() {
          _menuItems = menu.isEmpty ? _getFallbackMenuItems() : menu;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _menuItems = _getFallbackMenuItems();
          _isLoading = false;
        });
      }
    }
  }

  void _goToDashboard() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const RestaurantMain()),
      (route) => false,
    );
  }

  List<MenuItemModel> _getFallbackMenuItems() {
    return [
      MenuItemModel(
        id: 'mock-1',
        name: 'Chicken Biryani',
        description: 'Authentic Hyderabadi chicken biryani with basmati rice and rich spices.',
        price: 229.0,
        category: 'Biryani',
        isAvailable: true,
        imageUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?q=80&w=400&auto=format&fit=crop',
        isSpecial: false,
        preparationTime: 20,
        isVeg: false,
      ),
      MenuItemModel(
        id: 'mock-2',
        name: 'Veg Biryani',
        description: 'Fragrant basmati rice layered with fresh garden vegetables.',
        price: 169.0,
        category: 'Biryani',
        isAvailable: true,
        imageUrl: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?q=80&w=400&auto=format&fit=crop',
        isSpecial: false,
        preparationTime: 15,
        isVeg: true,
      ),
      MenuItemModel(
        id: 'mock-3',
        name: 'Masala Dosa',
        description: 'Crispy rice crepe filled with potato masala served with sambar and chutney.',
        price: 89.0,
        category: 'Tiffin',
        isAvailable: true,
        imageUrl: 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?q=80&w=400&auto=format&fit=crop',
        isSpecial: false,
        preparationTime: 10,
        isVeg: true,
      ),
      MenuItemModel(
        id: 'mock-4',
        name: 'Paneer Butter Masala',
        description: 'Soft cottage cheese cubes in rich creamy tomato based gravy.',
        price: 199.0,
        category: 'Meals',
        isAvailable: true,
        imageUrl: 'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?q=80&w=400&auto=format&fit=crop',
        isSpecial: false,
        preparationTime: 15,
        isVeg: true,
      ),
      MenuItemModel(
        id: 'mock-5',
        name: 'Chocolate Cake',
        description: 'Decadent double chocolate cake slice topped with rich glaze.',
        price: 129.0,
        category: 'Sweets',
        isAvailable: false,
        imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?q=80&w=400&auto=format&fit=crop',
        isSpecial: false,
        preparationTime: 5,
        isVeg: true,
      ),
      MenuItemModel(
        id: 'mock-6',
        name: 'Cold Coffee',
        description: 'Chilled rich coffee blended with milk and vanilla ice cream.',
        price: 99.0,
        category: 'Drinks',
        isAvailable: true,
        imageUrl: 'https://images.unsplash.com/photo-1517701604599-bb29b565090c?q=80&w=400&auto=format&fit=crop',
        isSpecial: false,
        preparationTime: 5,
        isVeg: true,
      ),
    ];
  }

  bool _isValidUrl(String url) {
    if (url.isEmpty) return false;
    return Uri.tryParse(url)?.hasAbsolutePath == true;
  }

  @override
  Widget build(BuildContext context) {
    R.init(context);
    final userProv = Provider.of<UserProvider>(context);
    final restaurantId = userProv.phone;

    final displayItems = _menuItems.isEmpty && !_isLoading
        ? _getFallbackMenuItems()
        : _menuItems;

    final filteredItems = displayItems.where((item) {
      final matchesSearch = item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          item.category.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'All' ||
          item.category.toLowerCase() == _selectedCategory.toLowerCase();
      return matchesSearch && matchesCategory;
    }).toList();

    // Group items by category
    Map<String, List<MenuItemModel>> categorizedItems = {};
    for (var item in filteredItems) {
      categorizedItems.putIfAbsent(item.category, () => []).add(item);
    }

    return PopScope(
      canPop: !widget.isStandalone,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (widget.isStandalone) {
          _goToDashboard();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF090909),
        body: Column(
          children: [
            _buildMenuHeader(restaurantId),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFEF3F2F)),
                      ),
                    )
                  : RefreshIndicator(
                      color: const Color(0xFFEF3F2F),
                      backgroundColor: const Color(0xFF141414),
                      onRefresh: _loadMenu,
                      child: CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(
                            child: _buildStatsCard(displayItems),
                          ),
                          SliverToBoxAdapter(
                            child: _buildSearchBar(),
                          ),
                          SliverToBoxAdapter(
                            child: _buildCategoryChips(),
                          ),
                          const SliverToBoxAdapter(
                            child: SizedBox(height: 10),
                          ),
                          if (filteredItems.isEmpty)
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: _buildFilterEmptyState(),
                            )
                          else
                            SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  String category = categorizedItems.keys.elementAt(index);
                                  List<MenuItemModel> categoryItems = categorizedItems[category]!;
                                  return _buildCategorySection(restaurantId, category, categoryItems);
                                },
                                childCount: categorizedItems.length,
                              ),
                            ),
                          // Extra space to clear the floating bottom navigation bar
                          const SliverToBoxAdapter(
                            child: SizedBox(height: 120),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuHeader(String restaurantId) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF090909),
            Color(0xFF141414),
            Color(0xFF230909),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -40,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEF3F2F).withOpacity(0.22),
                    blurRadius: 36,
                    spreadRadius: 18,
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
              child: Row(
                children: [
                  if (widget.isStandalone) ...[
                    GestureDetector(
                      onTap: _goToDashboard,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141414),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.08)),
                        ),
                        child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "BiteX99 Menu",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Partner Control Panel",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.5),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showAddItemDialog(restaurantId),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEF3F2F), Color(0xFFC72C1E)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEF3F2F).withOpacity(0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 16, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            "Add Item",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(List<MenuItemModel> items) {
    final total = items.length;
    final available = items.where((x) => x.isAvailable).length;
    final soldOut = total - available;

    return Container(
      margin: const EdgeInsets.fromLTRB(18, 14, 18, 6),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.05),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem("Total Items", total.toString(), Colors.white),
          Container(width: 1, height: 28, color: Colors.white.withOpacity(0.08)),
          _buildStatItem("Active Dishes", available.toString(), const Color(0xFF22C55E)),
          Container(width: 1, height: 28, color: Colors.white.withOpacity(0.08)),
          _buildStatItem("Sold Out", soldOut.toString(), const Color(0xFFEF3F2F)),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: Colors.white.withOpacity(0.45),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF141414),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
        ),
        child: TextField(
          onChanged: (val) {
            setState(() {
              _searchQuery = val;
            });
          },
          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
          cursorColor: const Color(0xFFEF3F2F),
          decoration: InputDecoration(
            hintText: "Search your culinary vault...",
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 13, fontWeight: FontWeight.w500),
            prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.4), size: 20),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    final categories = ['All', 'Biryani', 'Meals', 'Tiffin', 'Snacks', 'Sweets', 'Drinks'];
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final selected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = cat;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFFEF3F2F) : const Color(0xFF141414),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected ? const Color(0xFFEF3F2F) : Colors.white.withOpacity(0.06),
                    width: 1.2,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: const Color(0xFFEF3F2F).withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ]
                      : [],
                ),
                child: Center(
                  child: Text(
                    cat,
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.white.withOpacity(0.65),
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 54, color: Colors.white.withOpacity(0.2)),
            const SizedBox(height: 16),
            const Text(
              "No culinary match found",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              "Try searching or filtering for something else",
              style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.4)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(String restaurantId, String category, List<MenuItemModel> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
          child: Row(
            children: [
              Text(
                category.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFEF3F2F),
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 1.0,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return _buildMenuItemCard(restaurantId, items[index]);
          },
        ),
      ],
    );
  }

  Widget _buildVegBadge(bool isVeg) {
    final color = isVeg ? const Color(0xFF22C55E) : const Color(0xFFEF3F2F);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.25), width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.7),
                  blurRadius: 4,
                  spreadRadius: 1,
                )
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text(
            isVeg ? 'VEG' : 'NON-VEG',
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w900,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItemCard(String restaurantId, MenuItemModel item) {
    final fallbackUrl = 'https://images.unsplash.com/photo-1498837167922-ddd27525d352?q=80&w=200&auto=format&fit=crop';
    
    final imageWidget = Container(
      width: 82,
      height: 82,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06), width: 1.0),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: _isValidUrl(item.imageUrl)
            ? Image.network(
                item.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Image.network(
                    fallbackUrl,
                    fit: BoxFit.cover,
                  );
                },
              )
            : Image.network(
                fallbackUrl,
                fit: BoxFit.cover,
              ),
      ),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.05),
          width: 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          imageWidget,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                _buildVegBadge(item.isVeg),
                const SizedBox(height: 6),
                Text(
                  '₹${item.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFEF3F2F),
                  ),
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    item.description,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.45),
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _CustomSwitch(
                value: item.isAvailable,
                onChanged: (val) async {
                  HapticFeedback.lightImpact();
                  if (!item.id.startsWith('mock-')) {
                    await MenuService().updateMenuItem(restaurantId, item.id, {'available': val});
                    _loadMenu();
                  } else {
                    setState(() {
                      final idx = _menuItems.indexWhere((x) => x.id == item.id);
                      if (idx != -1) {
                        _menuItems[idx] = MenuItemModel(
                          id: item.id,
                          name: item.name,
                          description: item.description,
                          price: item.price,
                          category: item.category,
                          isAvailable: val,
                          imageUrl: item.imageUrl,
                          isSpecial: item.isSpecial,
                          preparationTime: item.preparationTime,
                          isVeg: item.isVeg,
                        );
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: 4),
              Text(
                item.isAvailable ? 'AVAILABLE' : 'SOLD OUT',
                style: TextStyle(
                  fontSize: 8.5,
                  color: item.isAvailable ? const Color(0xFF22C55E) : const Color(0xFFEF3F2F),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => _showEditItemDialog(restaurantId, item),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.06)),
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () async {
                      HapticFeedback.mediumImpact();
                      if (!item.id.startsWith('mock-')) {
                        await MenuService().deleteMenuItem(restaurantId, item.id);
                        _loadMenu();
                      } else {
                        setState(() {
                          _menuItems.removeWhere((x) => x.id == item.id);
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF3F2F).withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFEF3F2F).withOpacity(0.2)),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFEF3F2F),
                        size: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditItemDialog(String restaurantId, MenuItemModel item) {
    final nameController = TextEditingController(text: item.name);
    final priceController = TextEditingController(text: item.price.toStringAsFixed(0));
    final descController = TextEditingController(text: item.description);
    final categoryController = TextEditingController(text: item.category);
    bool isVeg = item.isVeg;
    Uint8List? imageBytes;
    String imageName = '';
    bool isUploading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF141414),
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.2),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Edit Dish Details',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close_rounded, color: Colors.white.withOpacity(0.5), size: 20),
                )
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDialogLabel('Item Name *'),
                  _buildDialogField(nameController, 'Enter item name'),
                  const SizedBox(height: 12),
                  
                  _buildDialogLabel('Item Image'),
                  Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0C0C0C),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.08)),
                          image: imageBytes != null
                              ? DecorationImage(image: MemoryImage(imageBytes!), fit: BoxFit.cover)
                              : _isValidUrl(item.imageUrl)
                                  ? DecorationImage(image: NetworkImage(item.imageUrl), fit: BoxFit.cover)
                                  : null,
                        ),
                        child: imageBytes == null && !_isValidUrl(item.imageUrl)
                            ? Icon(Icons.fastfood_rounded, color: Colors.white.withOpacity(0.2))
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picker = ImagePicker();
                            final xFile = await picker.pickImage(source: ImageSource.gallery);
                            if (xFile != null) {
                              final bytes = await xFile.readAsBytes();
                              setDialogState(() {
                                imageBytes = bytes;
                                imageName = xFile.name;
                              });
                            }
                          },
                          icon: const Icon(Icons.cloud_upload_outlined, size: 16),
                          label: const Text('Change Image', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(color: Colors.white.withOpacity(0.12), width: 1.2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDialogLabel('Price (₹) *'),
                            _buildDialogField(priceController, '229', keyboardType: TextInputType.number),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDialogLabel('Category *'),
                            _buildDialogField(categoryController, 'Biryani'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _buildDialogLabel('Description'),
                  _buildDialogField(descController, 'Describe this dish...', maxLines: 2),
                  const SizedBox(height: 14),

                  _buildDialogLabel('Veg / Non-Veg Type'),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Veg'),
                        selected: isVeg,
                        onSelected: (val) => setDialogState(() => isVeg = true),
                        selectedColor: const Color(0xFF22C55E).withOpacity(0.12),
                        backgroundColor: const Color(0xFF0C0C0C),
                        labelStyle: TextStyle(
                          color: isVeg ? const Color(0xFF22C55E) : Colors.white.withOpacity(0.4),
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: isVeg ? const Color(0xFF22C55E).withOpacity(0.4) : Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Non-Veg'),
                        selected: !isVeg,
                        onSelected: (val) => setDialogState(() => isVeg = false),
                        selectedColor: const Color(0xFFEF3F2F).withOpacity(0.12),
                        backgroundColor: const Color(0xFF0C0C0C),
                        labelStyle: TextStyle(
                          color: !isVeg ? const Color(0xFFEF3F2F) : Colors.white.withOpacity(0.4),
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: !isVeg ? const Color(0xFFEF3F2F).withOpacity(0.4) : Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: TextStyle(color: Colors.white.withOpacity(0.5), fontWeight: FontWeight.w900, fontSize: 12)),
              ),
              ElevatedButton(
                onPressed: isUploading
                    ? null
                    : () async {
                        if (nameController.text.trim().isNotEmpty &&
                            priceController.text.trim().isNotEmpty &&
                            categoryController.text.trim().isNotEmpty) {
                          setDialogState(() => isUploading = true);

                          String imageUrl = item.imageUrl;
                          if (imageBytes != null) {
                            try {
                              imageUrl = await UploadService().uploadImage(imageBytes!, imageName, type: 'menu');
                            } catch (e) {
                              debugPrint('Image upload failed: $e');
                            }
                          }

                          final updatedData = {
                            'name': nameController.text.trim(),
                            'description': descController.text.trim(),
                            'price': double.tryParse(priceController.text) ?? 0.0,
                            'category': categoryController.text.trim(),
                            'imageUrl': imageUrl,
                            'isVeg': isVeg,
                          };

                          if (!item.id.startsWith('mock-')) {
                            await MenuService().updateMenuItem(restaurantId, item.id, updatedData);
                            _loadMenu();
                          } else {
                            setState(() {
                              final idx = _menuItems.indexWhere((x) => x.id == item.id);
                              if (idx != -1) {
                                _menuItems[idx] = MenuItemModel(
                                  id: item.id,
                                  name: nameController.text.trim(),
                                  description: descController.text.trim(),
                                  price: double.tryParse(priceController.text) ?? 0.0,
                                  category: categoryController.text.trim(),
                                  isAvailable: item.isAvailable,
                                  imageUrl: imageUrl,
                                  isSpecial: item.isSpecial,
                                  preparationTime: item.preparationTime,
                                  isVeg: isVeg,
                                );
                              }
                            });
                          }

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF3F2F),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isUploading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddItemDialog(String restaurantId) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final descController = TextEditingController();
    final categoryController = TextEditingController();
    bool isVeg = true;
    Uint8List? imageBytes;
    String imageName = '';
    bool isUploading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF141414),
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.2),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Add New Dish',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close_rounded, color: Colors.white.withOpacity(0.5), size: 20),
                )
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDialogLabel('Item Name *'),
                  _buildDialogField(nameController, 'Enter item name'),
                  const SizedBox(height: 12),
                  
                  _buildDialogLabel('Item Image'),
                  Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0C0C0C),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.08)),
                          image: imageBytes != null
                              ? DecorationImage(image: MemoryImage(imageBytes!), fit: BoxFit.cover)
                              : null,
                        ),
                        child: imageBytes == null
                            ? Icon(Icons.image_outlined, color: Colors.white.withOpacity(0.2))
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picker = ImagePicker();
                            final xFile = await picker.pickImage(source: ImageSource.gallery);
                            if (xFile != null) {
                              final bytes = await xFile.readAsBytes();
                              setDialogState(() {
                                imageBytes = bytes;
                                imageName = xFile.name;
                              });
                            }
                          },
                          icon: const Icon(Icons.cloud_upload_outlined, size: 16),
                          label: const Text('Upload Image', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(color: Colors.white.withOpacity(0.12), width: 1.2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDialogLabel('Price (₹) *'),
                            _buildDialogField(priceController, '229', keyboardType: TextInputType.number),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDialogLabel('Category *'),
                            _buildDialogField(categoryController, 'Biryani'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _buildDialogLabel('Description'),
                  _buildDialogField(descController, 'Describe this dish...', maxLines: 2),
                  const SizedBox(height: 14),

                  _buildDialogLabel('Veg / Non-Veg Type'),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Veg'),
                        selected: isVeg,
                        onSelected: (val) => setDialogState(() => isVeg = true),
                        selectedColor: const Color(0xFF22C55E).withOpacity(0.12),
                        backgroundColor: const Color(0xFF0C0C0C),
                        labelStyle: TextStyle(
                          color: isVeg ? const Color(0xFF22C55E) : Colors.white.withOpacity(0.4),
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: isVeg ? const Color(0xFF22C55E).withOpacity(0.4) : Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Non-Veg'),
                        selected: !isVeg,
                        onSelected: (val) => setDialogState(() => isVeg = false),
                        selectedColor: const Color(0xFFEF3F2F).withOpacity(0.12),
                        backgroundColor: const Color(0xFF0C0C0C),
                        labelStyle: TextStyle(
                          color: !isVeg ? const Color(0xFFEF3F2F) : Colors.white.withOpacity(0.4),
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: !isVeg ? const Color(0xFFEF3F2F).withOpacity(0.4) : Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: TextStyle(color: Colors.white.withOpacity(0.5), fontWeight: FontWeight.w900, fontSize: 12)),
              ),
              ElevatedButton(
                onPressed: isUploading
                    ? null
                    : () async {
                        if (nameController.text.trim().isNotEmpty &&
                            priceController.text.trim().isNotEmpty &&
                            categoryController.text.trim().isNotEmpty) {
                          setDialogState(() => isUploading = true);

                          String imageUrl = '';
                          if (imageBytes != null) {
                            try {
                              imageUrl = await UploadService().uploadImage(imageBytes!, imageName, type: 'menu');
                            } catch (e) {
                              debugPrint('Image upload failed: $e');
                            }
                          }

                          await MenuService().addMenuItem(restaurantId, {
                            'name': nameController.text.trim(),
                            'description': descController.text.trim(),
                            'price': double.tryParse(priceController.text) ?? 0.0,
                            'category': categoryController.text.trim(),
                            'available': true,
                            'imageUrl': imageUrl,
                            'isSpecial': false,
                            'preparationTime': 15,
                            'isVeg': isVeg,
                          });

                          if (context.mounted) {
                            Navigator.pop(context);
                            _loadMenu();
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF3F2F),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isUploading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Add Dish', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDialogLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: Colors.white.withOpacity(0.5),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDialogField(TextEditingController controller, String hint, {TextInputType? keyboardType, int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0C0C0C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
        cursorColor: const Color(0xFFEF3F2F),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 12, fontWeight: FontWeight.w500),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }
}

class _CustomSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _CustomSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: 44,
        height: 22,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99),
          color: value ? const Color(0xFFEF3F2F) : const Color(0xFF1E1E1E),
          border: Border.all(
            color: value ? const Color(0xFFEF3F2F) : Colors.white.withOpacity(0.12),
            width: 1.5,
          ),
          boxShadow: value
              ? [
                  BoxShadow(
                    color: const Color(0xFFEF3F2F).withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ]
              : [],
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              left: value ? 22 : 2,
              top: 2,
              child: Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    )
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
