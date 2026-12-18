import 'package:flutter/material.dart';

void main() {
  runApp(const FoodDeliveryApp());
}

const Color orange = Color(0xFFFF6B00);
const Color dark = Color(0xFF202033);
const Color pageBg = Color(0xFFF7F7FB);

class FoodDeliveryApp extends StatelessWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Food Delivery',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pageBg,
        colorScheme: ColorScheme.fromSeed(seedColor: orange),
        appBarTheme: const AppBarTheme(
          backgroundColor: pageBg,
          foregroundColor: dark,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

class FoodCategory {
  final String name;
  final String emoji;

  const FoodCategory(this.name, this.emoji);
}

class FoodItem {
  final String name;
  final String category;
  final String description;
  final String emoji;
  final double price;
  final double rating;
  final String reviews;

  const FoodItem({
    required this.name,
    required this.category,
    required this.description,
    required this.emoji,
    required this.price,
    required this.rating,
    required this.reviews,
  });
}

const List<FoodCategory> categories = [
  FoodCategory('Pizza', '🍕'),
  FoodCategory('Burgers', '🍔'),
  FoodCategory('Chicken', '🍗'),
  FoodCategory('Drinks', '🥤'),
  FoodCategory('Pasta', '🍝'),
  FoodCategory('Desserts', '🍰'),
  FoodCategory('Seafood', '🍤'),
  FoodCategory('Salads', '🥗'),
];

const List<FoodItem> foods = [
  FoodItem(
    name: 'Margherita Pizza',
    category: 'Pizza',
    description: 'Classic pizza with tomato sauce, mozzarella cheese and fresh basil.',
    emoji: '🍕',
    price: 12.99,
    rating: 4.8,
    reviews: '2.5k',
  ),
  FoodItem(
    name: 'Classic Burger',
    category: 'Burgers',
    description: 'Juicy beef burger with cheese, lettuce, tomato and our special sauce.',
    emoji: '🍔',
    price: 9.99,
    rating: 4.7,
    reviews: '1.8k',
  ),
  FoodItem(
    name: 'Crispy Chicken',
    category: 'Chicken',
    description: 'Crispy golden chicken served with a delicious house dipping sauce.',
    emoji: '🍗',
    price: 11.50,
    rating: 4.9,
    reviews: '1.2k',
  ),
  FoodItem(
    name: 'Cold Cola',
    category: 'Drinks',
    description: 'A refreshing cold drink served with ice.',
    emoji: '🥤',
    price: 2.50,
    rating: 4.6,
    reviews: '900',
  ),
  FoodItem(
    name: 'Creamy Pasta',
    category: 'Pasta',
    description: 'Pasta tossed in a creamy sauce with herbs and parmesan.',
    emoji: '🍝',
    price: 10.99,
    rating: 4.7,
    reviews: '760',
  ),
  FoodItem(
    name: 'Chocolate Cake',
    category: 'Desserts',
    description: 'Soft chocolate cake topped with rich chocolate cream.',
    emoji: '🍰',
    price: 5.99,
    rating: 4.8,
    reviews: '640',
  ),
  FoodItem(
    name: 'Fried Shrimp',
    category: 'Seafood',
    description: 'Crunchy fried shrimp with a fresh lemon dipping sauce.',
    emoji: '🍤',
    price: 14.99,
    rating: 4.6,
    reviews: '520',
  ),
  FoodItem(
    name: 'Fresh Salad',
    category: 'Salads',
    description: 'Fresh vegetables with a light and tasty dressing.',
    emoji: '🥗',
    price: 6.50,
    rating: 4.5,
    reviews: '410',
  ),
];

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;
  final Map<String, int> cart = {};
  final Set<String> favorites = {};

  int get cartCount => cart.values.fold(0, (sum, quantity) => sum + quantity);

  void addToCart(FoodItem food) {
    setState(() {
      cart[food.name] = (cart[food.name] ?? 0) + 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${food.name} added to cart'),
        duration: const Duration(seconds: 1),
        backgroundColor: orange,
      ),
    );
  }

  void toggleFavorite(FoodItem food) {
    setState(() {
      if (favorites.contains(food.name)) {
        favorites.remove(food.name);
      } else {
        favorites.add(food.name);
      }
    });
  }

  void openDetails(FoodItem food) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodDetailsPage(
          food: food,
          isFavorite: favorites.contains(food.name),
          onFavorite: () => toggleFavorite(food),
          onAdd: () => addToCart(food),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onAdd: addToCart,
        onOpenFood: openDetails,
        onOpenCategories: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CategoriesPage(onOpenFood: openDetails),
            ),
          );
        },
        onOpenPopular: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PopularPage(onOpenFood: openDetails, onAdd: addToCart),
            ),
          );
        },
        onCategorySelected: (category) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PopularPage(
                title: category,
                selectedCategory: category,
                onOpenFood: openDetails,
                onAdd: addToCart,
              ),
            ),
          );
        },
        favorites: favorites,
        onFavorite: toggleFavorite,
      ),
      OrdersPage(cart: cart, onAdd: addToCart),
      FavoritesPage(
        favorites: favorites,
        onOpenFood: openDetails,
        onFavorite: toggleFavorite,
      ),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => setState(() => selectedIndex = index),
        indicatorColor: orange.withValues(alpha: 0.13),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: orange),
            label: 'Home',
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long, color: orange),
            label: 'Orders${cartCount > 0 ? ' ($cartCount)' : ''}',
          ),
          const NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite, color: orange),
            label: 'Favorites',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: orange),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final void Function(FoodItem) onAdd;
  final void Function(FoodItem) onOpenFood;
  final VoidCallback onOpenCategories;
  final VoidCallback onOpenPopular;
  final void Function(String) onCategorySelected;
  final Set<String> favorites;
  final void Function(FoodItem) onFavorite;

  const HomePage({
    super.key,
    required this.onAdd,
    required this.onOpenFood,
    required this.onOpenCategories,
    required this.onOpenPopular,
    required this.onCategorySelected,
    required this.favorites,
    required this.onFavorite,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String searchText = '';

  @override
  Widget build(BuildContext context) {
    final visibleFoods = foods
        .where((food) => food.name.toLowerCase().contains(searchText.toLowerCase()))
        .take(4)
        .toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF8A00), Color(0xFFFF5B00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(Icons.restaurant_menu, color: Colors.white, size: 32),
                        SizedBox(height: 18),
                        Text(
                          'Good afternoon',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          "Craving something delicious?\nWe've got you covered!",
                          style: TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const Text('🍔', style: TextStyle(fontSize: 92)),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                onChanged: (value) => setState(() => searchText = value),
                decoration: InputDecoration(
                  hintText: 'Search food...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: const Icon(Icons.tune),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SectionHeading(title: 'Categories', onSeeAll: widget.onOpenCategories),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 112,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length > 4 ? 4 : categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return GestureDetector(
                    onTap: () => widget.onCategorySelected(category.name),
                    child: Container(
                      width: 88,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: orange.withValues(alpha: 0.15)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(category.emoji, style: const TextStyle(fontSize: 38)),
                          const SizedBox(height: 5),
                          Text(
                            category.name,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SectionHeading(title: 'Popular 🔥', onSeeAll: widget.onOpenPopular),
          ),
          if (visibleFoods.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: Text('No food found. Try another search.')),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) => FoodCard(
                    food: visibleFoods[index],
                    onTap: () => widget.onOpenFood(visibleFoods[index]),
                    onAdd: () => widget.onAdd(visibleFoods[index]),
                    isFavorite: widget.favorites.contains(visibleFoods[index].name),
                    onFavorite: () => widget.onFavorite(visibleFoods[index]),
                  ),
                  childCount: visibleFoods.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;

  const SectionHeading({super.key, required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          TextButton(
            onPressed: onSeeAll,
            child: const Text(
              'See All  →',
              style: TextStyle(color: orange, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class FoodCard extends StatelessWidget {
  final FoodItem food;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final bool isFavorite;
  final VoidCallback onFavorite;

  const FoodCard({
    super.key,
    required this.food,
    required this.onTap,
    required this.onAdd,
    required this.isFavorite,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          height: 125,
          child: Row(
            children: [
              Container(
                width: 118,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE6D2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(child: Text(food.emoji, style: const TextStyle(fontSize: 66))),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(11, 9, 10, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              food.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                          ),
                          InkWell(
                            onTap: onFavorite,
                            child: Icon(
                              isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: isFavorite ? Colors.red : Colors.grey,
                              size: 21,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '⭐ ${food.rating} (${food.reviews} reviews)',
                        style: const TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '\$${food.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: orange,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: onAdd,
                            icon: const Icon(Icons.add_shopping_cart, size: 15),
                            label: const Text('Add'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: orange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              minimumSize: const Size(0, 34),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoriesPage extends StatelessWidget {
  final void Function(FoodItem) onOpenFood;

  const CategoriesPage({super.key, required this.onOpenFood});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Categories')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final count = foods.where((food) => food.category == category.name).length;
          return Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              leading: CircleAvatar(
                radius: 27,
                backgroundColor: const Color(0xFFFFE6D2),
                child: Text(category.emoji, style: const TextStyle(fontSize: 30)),
              ),
              title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('$count food item${count == 1 ? '' : 's'}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 17),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PopularPage(
                      title: category.name,
                      selectedCategory: category.name,
                      onOpenFood: onOpenFood,
                      onAdd: (_) {},
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class PopularPage extends StatelessWidget {
  final String title;
  final String? selectedCategory;
  final void Function(FoodItem) onOpenFood;
  final void Function(FoodItem) onAdd;

  const PopularPage({
    super.key,
    this.title = 'Popular Foods',
    this.selectedCategory,
    required this.onOpenFood,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final list = selectedCategory == null
        ? foods
        : foods.where((food) => food.category == selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: list.isEmpty
          ? const Center(child: Text('No food items in this category yet.'))
          : ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: list.length,
        itemBuilder: (context, index) => FoodCard(
          food: list[index],
          onTap: () => onOpenFood(list[index]),
          onAdd: () => onAdd(list[index]),
          isFavorite: false,
          onFavorite: () {},
        ),
      ),
    );
  }
}

class FoodDetailsPage extends StatelessWidget {
  final FoodItem food;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onAdd;

  const FoodDetailsPage({
    super.key,
    required this.food,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Details'),
        actions: [
          IconButton(
            onPressed: onFavorite,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : dark,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 245,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE6D2),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(child: Text(food.emoji, style: const TextStyle(fontSize: 130))),
            ),
            const SizedBox(height: 22),
            Text(food.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('⭐ ${food.rating}  •  ${food.reviews} reviews  •  ${food.category}'),
            const SizedBox(height: 18),
            const Text('Description', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 7),
            Text(food.description, style: const TextStyle(fontSize: 15, height: 1.5)),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '\$${food.price.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 27, color: orange, fontWeight: FontWeight.bold),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    onAdd();
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.shopping_cart),
                  label: const Text('Add to Cart'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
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

class OrdersPage extends StatelessWidget {
  final Map<String, int> cart;
  final void Function(FoodItem) onAdd;

  const OrdersPage({super.key, required this.cart, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final cartFoods = foods.where((food) => (cart[food.name] ?? 0) > 0).toList();
    final total = cartFoods.fold<double>(
      0,
          (sum, food) => sum + food.price * (cart[food.name] ?? 0),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: cartFoods.isEmpty
          ? const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 75, color: Colors.black26),
            SizedBox(height: 12),
            Text('Your cart is empty', style: TextStyle(fontSize: 18)),
            Text('Add some delicious food to get started.'),
          ],
        ),
      )
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: cartFoods.length,
              itemBuilder: (context, index) {
                final food = cartFoods[index];
                final quantity = cart[food.name] ?? 0;
                return Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: Text(food.emoji, style: const TextStyle(fontSize: 35)),
                    title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('\$${food.price.toStringAsFixed(2)} × $quantity'),
                    trailing: Text(
                      '\$${(food.price * quantity).toStringAsFixed(2)}',
                      style: const TextStyle(color: orange, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Total: \$${total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Order placed successfully!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Checkout'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FavoritesPage extends StatelessWidget {
  final Set<String> favorites;
  final void Function(FoodItem) onOpenFood;
  final void Function(FoodItem) onFavorite;

  const FavoritesPage({
    super.key,
    required this.favorites,
    required this.onOpenFood,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final favoriteFoods = foods.where((food) => favorites.contains(food.name)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Favorites')),
      body: favoriteFoods.isEmpty
          ? const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border, size: 75, color: Colors.black26),
            SizedBox(height: 12),
            Text('No favorites yet', style: TextStyle(fontSize: 18)),
            Text('Tap the heart on a food item to save it.'),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: favoriteFoods.length,
        itemBuilder: (context, index) => FoodCard(
          food: favoriteFoods[index],
          onTap: () => onOpenFood(favoriteFoods[index]),
          onAdd: () {},
          isFavorite: true,
          onFavorite: () => onFavorite(favoriteFoods[index]),
        ),
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const SizedBox(height: 25),
          const CircleAvatar(
            radius: 52,
            backgroundColor: Color(0xFFFFE6D2),
            child: Icon(Icons.person, size: 65, color: orange),
          ),
          const SizedBox(height: 15),
          const Center(
            child: Text('Food Lover', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          ),
          const Center(child: Text('foodlover@example.com', style: TextStyle(color: Colors.grey))),
          const SizedBox(height: 30),
          const ProfileOption(icon: Icons.person_outline, title: 'Personal Information'),
          const ProfileOption(icon: Icons.location_on_outlined, title: 'Delivery Address'),
          const ProfileOption(icon: Icons.payment_outlined, title: 'Payment Methods'),
          const ProfileOption(icon: Icons.help_outline, title: 'Help & Support'),
          const ProfileOption(icon: Icons.settings_outlined, title: 'Settings'),
          const ProfileOption(icon: Icons.logout, title: 'Log Out'),
        ],
      ),
    );
  }
}

class ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;

  const ProfileOption({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        leading: Icon(icon, color: orange),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title selected')),
          );
        },
      ),
    );
  }
}