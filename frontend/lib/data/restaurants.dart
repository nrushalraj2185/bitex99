import '../models/models.dart';

class MockRestaurantMeta {
  final String offer;
  final int priceForOne;

  const MockRestaurantMeta({
    required this.offer,
    required this.priceForOne,
  });
}

final List<RestaurantModel> mockRestaurantsList = [];

final Map<String, MockRestaurantMeta> mockRestaurantMetadata = {
  'spicy-hub': const MockRestaurantMeta(offer: '20% OFF', priceForOne: 200),
  'royal-biryani-house': const MockRestaurantMeta(offer: 'Flat ₹100 OFF', priceForOne: 250),
  'pizza-street': const MockRestaurantMeta(offer: 'Buy 1 Get 1', priceForOne: 180),
  'south-tiffin-corner': const MockRestaurantMeta(offer: '10% OFF', priceForOne: 120),
  'sweet-cravings': const MockRestaurantMeta(offer: '15% OFF', priceForOne: 150),
};

// ─── Category tags for restaurants ───────────────────────────────────────────
final Map<String, List<String>> restaurantTags = {
  'spicy-hub': ['north-indian', 'chinese', 'rolls', 'chicken'],
  'royal-biryani-house': ['biryani', 'mughlai'],
  'pizza-street': ['pizza', 'fast-food', 'burger'],
  'south-tiffin-corner': ['dosa', 'south-indian', 'juice'],
  'sweet-cravings': ['cakes', 'desserts'],
};

// ─── Category tags for individual menu items ──────────────────────────────────
final Map<String, List<String>> menuItemTags = {
  // Spicy Hub
  'butter-chicken': ['north-indian', 'chicken'],
  'paneer-butter-masala': ['north-indian'],
  'chicken-fried-rice': ['chinese', 'rice'],
  'egg-rolls': ['rolls'],
  'chicken-manchurian': ['chinese'],
  // Royal Biryani House
  'chicken-biryani': ['biryani', 'chicken'],
  'mutton-biryani': ['biryani'],
  'veg-biryani': ['biryani'],
  // Pizza Street
  'margherita-pizza': ['pizza'],
  'farmhouse-pizza': ['pizza'],
  'chicken-pepperoni-pizza': ['pizza', 'chicken'],
  'chicken-burger': ['burger', 'fast-food'],
  // South Tiffin Corner
  'masala-dosa': ['dosa', 'south-indian'],
  'idli-vada-combo': ['dosa', 'south-indian'],
  'filter-coffee': ['juice', 'beverages'],
  'mango-lassi': ['juice', 'beverages'],
  // Sweet Cravings
  'chocolate-cake': ['cakes', 'desserts'],
  'gulab-jamun': ['sweets', 'desserts'],
  'brownie': ['cakes', 'desserts'],
};

// ─── Extra menu items for under-represented categories ────────────────────────
final Map<String, List<MenuItemModel>> extraMenuItems = {
  'spicy-hub': [
    MenuItemModel(
      id: 'egg-rolls',
      restaurantId: 'spicy-hub',
      category: 'Rolls',
      name: 'Egg Rolls',
      description: 'Crispy golden roll stuffed with spiced scrambled egg, onion and capsicum, served with mint chutney.',
      price: 99.0,
      imageUrl: 'https://images.unsplash.com/photo-1626700051175-6518c4793f4f?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: false,
    ),
    MenuItemModel(
      id: 'chicken-manchurian',
      restaurantId: 'spicy-hub',
      category: 'Chinese',
      name: 'Chicken Manchurian',
      description: 'Crispy fried chicken balls tossed in tangy Manchurian sauce with spring onions and ginger.',
      price: 219.0,
      imageUrl: 'https://images.unsplash.com/photo-1585032226651-759b368d7246?q=80&w=400&auto=format&fit=crop',
      isVeg: false,
      available: true,
      isSpecial: true,
    ),
  ],
  'pizza-street': [
    MenuItemModel(
      id: 'chicken-burger',
      restaurantId: 'pizza-street',
      category: 'Burger',
      name: 'Chicken Burger',
      description: 'Juicy flame-grilled chicken patty, crisp lettuce, cheddar cheese and smoky sauce in a toasted bun.',
      price: 149.0,
      imageUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?q=80&w=400&auto=format&fit=crop',
      isVeg: false,
      available: true,
      isSpecial: true,
    ),
  ],
  'south-tiffin-corner': [
    MenuItemModel(
      id: 'mango-lassi',
      restaurantId: 'south-tiffin-corner',
      category: 'Beverages',
      name: 'Mango Lassi',
      description: 'Chilled thick mango lassi blended with fresh yogurt, ripe Alphonso mango pulp and a pinch of cardamom.',
      price: 59.0,
      imageUrl: 'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: false,
    ),
  ],
};

/// Returns all menu items for a restaurant, merging core + extra items.
List<MenuItemModel> getFullMenu(String restaurantId) {
  final core = mockRestaurantMenus[restaurantId] ?? [];
  final extra = extraMenuItems[restaurantId] ?? [];
  return [...core, ...extra];
}
final Map<String, List<MenuItemModel>> mockRestaurantMenus = {
  'spicy-hub': [
    MenuItemModel(
      id: 'butter-chicken',
      restaurantId: 'spicy-hub',
      category: 'Recommended',
      name: 'Butter Chicken',
      description: 'Creamy tomato gravy with tender chicken pieces. Rich, mildly sweet and deeply flavorful.',
      price: 249.0,
      imageUrl: 'https://images.unsplash.com/photo-1603894584373-5ac82b2ae398?q=80&w=400&auto=format&fit=crop',
      isVeg: false,
      available: true,
      isSpecial: true,
    ),
    MenuItemModel(
      id: 'paneer-butter-masala',
      restaurantId: 'spicy-hub',
      category: 'Recommended',
      name: 'Paneer Butter Masala',
      description: 'Soft paneer cubes cooked in rich buttery gravy. Perfect pairing with butter naan or rice.',
      price: 199.0,
      imageUrl: 'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: true,
    ),
    MenuItemModel(
      id: 'chicken-fried-rice',
      restaurantId: 'spicy-hub',
      category: 'Recommended',
      name: 'Chicken Fried Rice',
      description: 'Wok tossed rice with chicken pieces, egg and fresh vegetables in oriental sauces.',
      price: 179.0,
      imageUrl: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?q=80&w=400&auto=format&fit=crop',
      isVeg: false,
      available: true,
      isSpecial: false,
    ),
  ],
  'royal-biryani-house': [
    MenuItemModel(
      id: 'chicken-biryani',
      restaurantId: 'royal-biryani-house',
      category: 'Recommended',
      name: 'Chicken Biryani',
      description: 'Aromatic basmati rice layered with spicy marinated chicken masala and slow-cooked on dum.',
      price: 229.0,
      imageUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?q=80&w=400&auto=format&fit=crop',
      isVeg: false,
      available: true,
      isSpecial: true,
    ),
    MenuItemModel(
      id: 'mutton-biryani',
      restaurantId: 'royal-biryani-house',
      category: 'Recommended',
      name: 'Mutton Biryani',
      description: 'Slow-cooked tender mutton layered with fragrant basmati rice, saffron and ghee.',
      price: 299.0,
      imageUrl: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?q=80&w=400&auto=format&fit=crop',
      isVeg: false,
      available: true,
      isSpecial: true,
    ),
    MenuItemModel(
      id: 'veg-biryani',
      restaurantId: 'royal-biryani-house',
      category: 'Recommended',
      name: 'Veg Biryani',
      description: 'Basmati rice cooked with fresh seasonal vegetables and authentic spices, served with raita.',
      price: 169.0,
      imageUrl: 'https://images.unsplash.com/photo-1642821373181-696a54913e93?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: false,
    ),
  ],
  'pizza-street': [
    MenuItemModel(
      id: 'margherita-pizza',
      restaurantId: 'pizza-street',
      category: 'Recommended',
      name: 'Margherita Pizza',
      description: 'Classic single cheese pizza with fresh hand-crushed Italian tomato sauce and basil leaves.',
      price: 199.0,
      imageUrl: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: true,
    ),
    MenuItemModel(
      id: 'farmhouse-pizza',
      restaurantId: 'pizza-street',
      category: 'Recommended',
      name: 'Farmhouse Pizza',
      description: 'Super cheesy pizza loaded with capsicum, red onion, vine-ripe tomatoes and sweet corn.',
      price: 249.0,
      imageUrl: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: false,
    ),
    MenuItemModel(
      id: 'chicken-pepperoni-pizza',
      restaurantId: 'pizza-street',
      category: 'Recommended',
      name: 'Chicken Pepperoni Pizza',
      description: 'Cheesy pizza topped with abundance of spicy sliced chicken pepperoni and herbs.',
      price: 299.0,
      imageUrl: 'https://images.unsplash.com/photo-1628840042765-356cda07504e?q=80&w=400&auto=format&fit=crop',
      isVeg: false,
      available: true,
      isSpecial: true,
    ),
  ],
  'south-tiffin-corner': [
    MenuItemModel(
      id: 'masala-dosa',
      restaurantId: 'south-tiffin-corner',
      category: 'Recommended',
      name: 'Masala Dosa',
      description: 'Crispy fermented rice and lentil crepe filled with aromatic mashed potato masala. Served with sambar.',
      price: 89.0,
      imageUrl: 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: true,
    ),
    MenuItemModel(
      id: 'idli-vada-combo',
      restaurantId: 'south-tiffin-corner',
      category: 'Recommended',
      name: 'Idli Vada Combo',
      description: 'Two soft steamed rice cakes (idli) and one crispy deep-fried lentil donut (vada) served hot.',
      price: 79.0,
      imageUrl: 'https://images.unsplash.com/photo-1601050690597-df056fb4ce78?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: true,
    ),
    MenuItemModel(
      id: 'filter-coffee',
      restaurantId: 'south-tiffin-corner',
      category: 'Recommended',
      name: 'Filter Coffee',
      description: 'Traditional hot frothy South Indian coffee brewed from chicory blend and milk.',
      price: 35.0,
      imageUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: false,
    ),
  ],
  'sweet-cravings': [
    MenuItemModel(
      id: 'chocolate-cake',
      restaurantId: 'sweet-cravings',
      category: 'Recommended',
      name: 'Chocolate Cake',
      description: 'Rich, moist and decadent layer cake covered in silky smooth dark chocolate frosting.',
      price: 129.0,
      imageUrl: 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: true,
    ),
    MenuItemModel(
      id: 'gulab-jamun',
      restaurantId: 'sweet-cravings',
      category: 'Recommended',
      name: 'Gulab Jamun',
      description: 'Soft milk-solid dumplings deep-fried and soaked in warm cardamom infused sugar syrup.',
      price: 99.0,
      imageUrl: 'https://images.unsplash.com/photo-1605697040389-16dd997e3a34?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: false,
    ),
    MenuItemModel(
      id: 'brownie',
      restaurantId: 'sweet-cravings',
      category: 'Recommended',
      name: 'Chocolate Brownie',
      description: 'Fudgy and chocolatey brownie slice topped with rich chocolate drizzle.',
      price: 119.0,
      imageUrl: 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?q=80&w=400&auto=format&fit=crop',
      isVeg: true,
      available: true,
      isSpecial: true,
    ),
  ],
};
