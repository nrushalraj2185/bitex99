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
        imageUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?q=80&w=200&auto=format&fit=crop',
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
        imageUrl: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?q=80&w=200&auto=format&fit=crop',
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
        imageUrl: 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?q=80&w=200&auto=format&fit=crop',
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
        imageUrl: 'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?q=80&w=200&auto=format&fit=crop',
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
        imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?q=80&w=200&auto=format&fit=crop',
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
        imageUrl: 'https://images.unsplash.com/photo-1517701604599-bb29b565090c?q=80&w=200&auto=format&fit=crop',
        isSpecial: false,
        preparationTime: 5,
        isVeg: true,
      ),
    ];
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
        backgroundColor: const Color(0xFFF8F8F8),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildMenuHeader(restaurantId),
              _buildSearchBar(),
              _buildCategoryChips(),
              const SizedBox(height: 8),
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary))
                    : filteredItems.isEmpty
                        ? _buildFilterEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 120),
                            itemCount: categorizedItems.length,
                            itemBuilder: (context, index) {
                              String category = categorizedItems.keys.elementAt(index);
                              List<MenuItemModel> categoryItems = categorizedItems[category]!;
                              return _buildCategorySection(restaurantId, category, categoryItems);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuHeader(String restaurantId) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
      child: Row(
        children: [
          if (widget.isStandalone) ...[
            GestureDetector(
              onTap: _goToDashboard,
              child: Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFEFEFEF)),
                ),
                child: const Icon(Icons.arrow_back, color: Color(0xFF151515), size: 20),
              ),
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Your Menu",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F0F0F),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  "Manage dishes, prices and availability",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF777777),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => _showAddItemDialog(restaurantId),
            icon: const Icon(Icons.add, size: 16, color: Colors.white),
            label: const Text(
              "Add Item",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF3F2F),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(color: const Color(0xFFEFEFEF), width: 1.5),
        ),
        child: TextField(
          onChanged: (val) {
            setState(() {
              _searchQuery = val;
            });
          },
          decoration: const InputDecoration(
            hintText: "Search menu items",
            hintStyle: TextStyle(color: Color(0xFF999999), fontSize: 13, fontWeight: FontWeight.w500),
            prefixIcon: Icon(Icons.search, color: Color(0xFF777777), size: 20),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 14),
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
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFF0F0F0F) : Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected ? const Color(0xFF0F0F0F) : const Color(0xFFEFEFEF),
                    width: 1.5,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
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
                      color: selected ? Colors.white : const Color(0xFF777777),
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_outlined, size: 64, color: Color(0xFF777777)),
          const SizedBox(height: 16),
          const Text(
            "No items found",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF151515)),
          ),
          const SizedBox(height: 6),
          const Text(
            "Try searching or filtering for something else",
            style: TextStyle(fontSize: 13, color: Color(0xFF777777)),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(String restaurantId, String category, List<MenuItemModel> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
          child: Row(
            children: [
              Text(
                category.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF777777),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 1,
                  color: const Color(0xFFEFEFEF),
                ),
              ),
            ],
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return _buildMenuItemCard(restaurantId, items[index]);
          },
        ),
      ],
    );
  }

  Widget _buildMenuItemCard(String restaurantId, MenuItemModel item) {
    final imageWidget = Container(
      width: 82,
      height: 82,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: item.imageUrl.isNotEmpty
            ? Image.network(
                item.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Image.network(
                    'https://images.unsplash.com/photo-1498837167922-ddd27525d352?q=80&w=200&auto=format&fit=crop',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error2, stackTrace2) {
                      return const Icon(
                        Icons.fastfood_rounded,
                        color: Color(0xFFEF3F2F),
                        size: 32,
                      );
                    },
                  );
                },
              )
            : const Icon(
                Icons.fastfood_rounded,
                color: Color(0xFFEF3F2F),
                size: 32,
              ),
      ),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: const Color(0xFFF0F0F0), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          imageWidget,
          const SizedBox(width: 14),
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
                        border: Border.all(color: item.isVeg ? Colors.green : Colors.red, width: 1.5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: item.isVeg ? Colors.green : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F0F0F),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${item.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFEF3F2F),
                  ),
                ),
                if (item.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF777777),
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
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: item.isAvailable,
                  onChanged: (val) async {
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
                  activeColor: const Color(0xFFEF3F2F),
                  activeTrackColor: const Color(0xFFEF3F2F).withOpacity(0.3),
                  inactiveThumbColor: const Color(0xFF777777),
                  inactiveTrackColor: Colors.black12,
                ),
              ),
              Text(
                item.isAvailable ? 'Available' : 'Sold Out',
                style: TextStyle(
                  fontSize: 10,
                  color: item.isAvailable ? const Color(0xFF22C55E) : const Color(0xFFEF3F2F),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => _showEditItemDialog(restaurantId, item),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.03),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        color: Color(0xFF777777),
                        size: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () async {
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
                        color: const Color(0xFFEF3F2F).withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFEF3F2F),
                        size: 16,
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
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Edit Menu Item',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F0F0F)),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Color(0xFF777777), size: 20),
                )
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0F0F0F)),
                    decoration: InputDecoration(
                      labelText: 'Item Name *',
                      labelStyle: const TextStyle(color: Color(0xFF777777)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEF3F2F), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEFEFEF), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F3F3),
                          borderRadius: BorderRadius.circular(12),
                          image: imageBytes != null
                              ? DecorationImage(image: MemoryImage(imageBytes!), fit: BoxFit.cover)
                              : item.imageUrl.isNotEmpty
                                  ? DecorationImage(image: NetworkImage(item.imageUrl), fit: BoxFit.cover)
                                  : null,
                        ),
                        child: imageBytes == null && item.imageUrl.isEmpty
                            ? const Icon(Icons.image, color: Color(0xFF777777))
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
                          label: const Text('Change Image', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF0F0F0F),
                            side: const BorderSide(color: Color(0xFFEFEFEF), width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0F0F0F)),
                    decoration: InputDecoration(
                      labelText: 'Price (₹) *',
                      labelStyle: const TextStyle(color: Color(0xFF777777)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEF3F2F), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEFEFEF), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: categoryController,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0F0F0F)),
                    decoration: InputDecoration(
                      labelText: 'Category *',
                      labelStyle: const TextStyle(color: Color(0xFF777777)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEF3F2F), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEFEFEF), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: descController,
                    style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF0F0F0F)),
                    decoration: InputDecoration(
                      labelText: 'Description',
                      labelStyle: const TextStyle(color: Color(0xFF777777)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEF3F2F), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEFEFEF), width: 1.5),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text(
                        'Veg / Non-Veg:',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1F1F1F)),
                      ),
                      const Spacer(),
                      ChoiceChip(
                        label: const Text('Veg'),
                        selected: isVeg,
                        onSelected: (val) => setDialogState(() => isVeg = true),
                        selectedColor: const Color(0xFF22C55E).withOpacity(0.12),
                        labelStyle: TextStyle(
                          color: isVeg ? const Color(0xFF22C55E) : const Color(0xFF777777),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: isVeg ? const Color(0xFF22C55E) : const Color(0xFFEFEFEF),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Non-Veg'),
                        selected: !isVeg,
                        onSelected: (val) => setDialogState(() => isVeg = false),
                        selectedColor: const Color(0xFFEF3F2F).withOpacity(0.12),
                        labelStyle: TextStyle(
                          color: !isVeg ? const Color(0xFFEF3F2F) : const Color(0xFF777777),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: !isVeg ? const Color(0xFFEF3F2F) : const Color(0xFFEFEFEF),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel', style: TextStyle(color: Color(0xFF777777), fontWeight: FontWeight.bold)),
              ),
              ElevatedButton(
                onPressed: isUploading
                    ? null
                    : () async {
                        if (nameController.text.isNotEmpty &&
                            priceController.text.isNotEmpty &&
                            categoryController.text.isNotEmpty) {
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isUploading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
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
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Add New Item',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F0F0F)),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Color(0xFF777777), size: 20),
                )
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0F0F0F)),
                    decoration: InputDecoration(
                      labelText: 'Item Name *',
                      labelStyle: const TextStyle(color: Color(0xFF777777)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEF3F2F), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEFEFEF), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F3F3),
                          borderRadius: BorderRadius.circular(12),
                          image: imageBytes != null
                              ? DecorationImage(image: MemoryImage(imageBytes!), fit: BoxFit.cover)
                              : null,
                        ),
                        child: imageBytes == null
                            ? const Icon(Icons.image, color: Color(0xFF777777))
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
                          label: const Text('Upload Image', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF0F0F0F),
                            side: const BorderSide(color: Color(0xFFEFEFEF), width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0F0F0F)),
                    decoration: InputDecoration(
                      labelText: 'Price (₹) *',
                      labelStyle: const TextStyle(color: Color(0xFF777777)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEF3F2F), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEFEFEF), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: categoryController,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0F0F0F)),
                    decoration: InputDecoration(
                      labelText: 'Category *',
                      labelStyle: const TextStyle(color: Color(0xFF777777)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEF3F2F), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEFEFEF), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: descController,
                    style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF0F0F0F)),
                    decoration: InputDecoration(
                      labelText: 'Description',
                      labelStyle: const TextStyle(color: Color(0xFF777777)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEF3F2F), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFEFEFEF), width: 1.5),
                      ),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text(
                        'Veg / Non-Veg:',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1F1F1F)),
                      ),
                      const Spacer(),
                      ChoiceChip(
                        label: const Text('Veg'),
                        selected: isVeg,
                        onSelected: (val) => setDialogState(() => isVeg = true),
                        selectedColor: const Color(0xFF22C55E).withOpacity(0.12),
                        labelStyle: TextStyle(
                          color: isVeg ? const Color(0xFF22C55E) : const Color(0xFF777777),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: isVeg ? const Color(0xFF22C55E) : const Color(0xFFEFEFEF),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Non-Veg'),
                        selected: !isVeg,
                        onSelected: (val) => setDialogState(() => isVeg = false),
                        selectedColor: const Color(0xFFEF3F2F).withOpacity(0.12),
                        labelStyle: TextStyle(
                          color: !isVeg ? const Color(0xFFEF3F2F) : const Color(0xFF777777),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: !isVeg ? const Color(0xFFEF3F2F) : const Color(0xFFEFEFEF),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel', style: TextStyle(color: Color(0xFF777777), fontWeight: FontWeight.bold)),
              ),
              ElevatedButton(
                onPressed: isUploading
                    ? null
                    : () async {
                        if (nameController.text.isNotEmpty &&
                            priceController.text.isNotEmpty &&
                            categoryController.text.isNotEmpty) {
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isUploading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Add Item', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }
}
