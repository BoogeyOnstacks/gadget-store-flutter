import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/controllers/cart_controller.dart';
import 'package:flutter_application_1/controllers/login_controller.dart';
import 'package:flutter_application_1/controllers/gadgets_controller.dart';
import 'Apiconfig.cartscreen.dart';


class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final LoginController loginController = Get.find<LoginController>();
  final CartController cartController = Get.find<CartController>();
  final GadgetsController gadgetsController = Get.find<GadgetsController>();

  @override
  void initState() {
    super.initState();
    print('=== DASHBOARD INIT ===');
    print('Login Controller userId: ${loginController.userId.value}');
    print('Gadgets loaded: ${gadgetsController.gadgetsList.length}');
  }

  @override
  Widget build(BuildContext context) {
    if (!loginController.isLoggedIn.value) {
      Future.delayed(Duration.zero, () => Get.offAllNamed('/login'));
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (loginController.userId.value <= 0) {
      Future.delayed(Duration.zero, () {
        Get.snackbar("Session Error", "Please login again",
            backgroundColor: Colors.red, colorText: Colors.white);
        Get.offAllNamed('/login');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pages = [
      HomePage(gadgetsController: gadgetsController),
      GadgetsTab(gadgetsController: gadgetsController),
      ProfilePage(),
      const SettingsPage(),
    ];

    final titles = ["Dashboard", "Gadgets", "Profile", "Settings"];

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        title: Text(titles[_selectedIndex],
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        actions: [
          Obx(() => Stack(
                alignment: Alignment.topRight,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart, color: Colors.white),
                    onPressed: _navigateToCartScreen,
                  ),
                  if (cartController.totalItems > 0)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: CircleAvatar(
                        radius: 8,
                        backgroundColor: Colors.redAccent,
                        child: Text(
                          cartController.totalItems.toString(),
                          style: const TextStyle(fontSize: 10, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              )),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.cyanAccent,
        unselectedItemColor: Colors.grey,
        backgroundColor: const Color(0xFF1A1A1A),
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.devices_rounded), label: "Gadgets"),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profile"),
          BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: "Settings"),
        ],
      ),
    );
  }

  void _navigateToCartScreen() {
    final userId = loginController.userId.value;
    if (userId <= 0) {
      Get.snackbar("Login Required", "Please login to view your cart",
          backgroundColor: Colors.orange, colorText: Colors.white);
      Get.toNamed('/login');
      return;
    }
    Get.to(() => CartScreen(userId: userId));
  }
}

// ─────────────────────────────────────────────
// HOME PAGE  (with search)
// ─────────────────────────────────────────────
class HomePage extends StatefulWidget {
  final GadgetsController gadgetsController;
  const HomePage({super.key, required this.gadgetsController});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CartController cartController = Get.find<CartController>();
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;

  Color _categoryColor(String? category) {
    switch (category) {
      case 'Audio':       return const Color(0xFF7C3AED);
      case 'Wearables':   return const Color(0xFF059669);
      case 'Smartphones': return const Color(0xFF2563EB);
      case 'Accessories': return const Color(0xFFD97706);
      default:            return const Color(0xFF6B7280);
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (widget.gadgetsController.isLoading.value) {
        return const Center(child: CircularProgressIndicator(color: Colors.cyanAccent));
      }

      if (widget.gadgetsController.errorMessage.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, color: Colors.grey, size: 64),
              const SizedBox(height: 16),
              Text(widget.gadgetsController.errorMessage.value,
                  style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: widget.gadgetsController.fetchGadgets,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent),
                child: const Text("Retry", style: TextStyle(color: Colors.black)),
              ),
            ],
          ),
        );
      }

      final filtered = widget.gadgetsController.gadgetsList.where((g) {
        final name     = g['name'].toString().toLowerCase();
        final category = g['category'].toString().toLowerCase();
        return name.contains(searchQuery.value) || category.contains(searchQuery.value);
      }).toList();

      return CustomScrollView(
        slivers: [
          // ── Search bar ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: searchController,
                style: const TextStyle(color: Colors.white),
                onChanged: (val) => searchQuery.value = val.toLowerCase(),
                decoration: InputDecoration(
                  hintText: "Search gadgets...",
                  hintStyle: const TextStyle(color: Colors.grey),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: Obx(() => searchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            searchController.clear();
                            searchQuery.value = '';
                          },
                        )
                      : const SizedBox()),
                  filled: true,
                  fillColor: const Color(0xFF2A2A2A),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          // ── Hero banner (only when not searching) ──
          if (searchQuery.value.isEmpty)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0EA5E9), Color(0xFF7C3AED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20, top: -20,
                      child: Container(
                        width: 150, height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("🔥 Hot Deals",
                              style: TextStyle(color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 6),
                          const Text("Latest Gadgets\nin Kenya",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2)),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text("Shop Now",
                                style: TextStyle(
                                    color: Color(0xFF7C3AED),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // ── Section title ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                searchQuery.value.isEmpty ? "All Products" : "Results for \"${searchQuery.value}\"",
                style: const TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // ── Empty state ──
          if (filtered.isEmpty)
            SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Column(
                    children: [
                      const Icon(Icons.search_off, color: Colors.grey, size: 64),
                      const SizedBox(height: 12),
                      Text("No results for \"${searchQuery.value}\"",
                          style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            ),

          // ── Products grid ──
          if (filtered.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final g = filtered[index];
                    return GadgetCard(
                      gadgetId:   int.tryParse(g['id'].toString()) ?? 0,
                      name:       g['name'] ?? '',
                      price:      double.tryParse(g['price'].toString()) ?? 0,
                      imageUrl:   g['image_url'] ?? '',
                      category:   g['category'] ?? '',
                      accentColor: _categoryColor(g['category']),
                    );
                  },
                  childCount: filtered.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.72,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      );
    });
  }
}

// ─────────────────────────────────────────────
// GADGETS TAB  (category filter)
// ─────────────────────────────────────────────
class GadgetsTab extends StatefulWidget {
  final GadgetsController gadgetsController;
  const GadgetsTab({super.key, required this.gadgetsController});

  @override
  State<GadgetsTab> createState() => _GadgetsTabState();
}

class _GadgetsTabState extends State<GadgetsTab> {
  String selectedCategory = 'All';
  final categories = ['All', 'Audio', 'Wearables', 'Smartphones', 'Accessories'];

  Color _categoryColor(String? category) {
    switch (category) {
      case 'Audio':       return const Color(0xFF7C3AED);
      case 'Wearables':   return const Color(0xFF059669);
      case 'Smartphones': return const Color(0xFF2563EB);
      case 'Accessories': return const Color(0xFFD97706);
      default:            return const Color(0xFF6B7280);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (widget.gadgetsController.isLoading.value) {
        return const Center(child: CircularProgressIndicator(color: Colors.cyanAccent));
      }

      final all = widget.gadgetsController.gadgetsList;
      final filtered = selectedCategory == 'All'
          ? all
          : all.where((g) => g['category'] == selectedCategory).toList();

      return Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected = cat == selectedCategory;
                return GestureDetector(
                  onTap: () => setState(() => selectedCategory = cat),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.cyanAccent : const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: Text(cat,
                        style: TextStyle(
                            color: isSelected ? Colors.black : Colors.white70,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: filtered.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (context, index) {
                final g = filtered[index];
                return GadgetCard(
                  gadgetId:    int.tryParse(g['id'].toString()) ?? 0,
                  name:        g['name'] ?? '',
                  price:       double.tryParse(g['price'].toString()) ?? 0,
                  imageUrl:    g['image_url'] ?? '',
                  category:    g['category'] ?? '',
                  accentColor: _categoryColor(g['category']),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}

// ─────────────────────────────────────────────
// GADGET CARD
// ─────────────────────────────────────────────
class GadgetCard extends StatelessWidget {
  final int gadgetId;
  final String name;
  final double price;
  final String imageUrl;
  final String category;
  final Color accentColor;

  GadgetCard({
    super.key,
    required this.gadgetId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.accentColor,
  });

  final CartController cartController = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.15),
            blurRadius: 8,
            spreadRadius: 1,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              height: 130,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                height: 130,
                color: const Color(0xFF2A2A2A),
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.cyanAccent),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                height: 130,
                color: const Color(0xFF2A2A2A),
                child: const Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(category,
                      style: TextStyle(color: accentColor, fontSize: 10, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 6),
                Text(name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text("KSh ${price.toStringAsFixed(0)}",
                    style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 34,
                  child: ElevatedButton(
                    onPressed: () {
                      cartController.addItem(CartItem(
                        gadgetId: gadgetId,
                        name: name,
                        price: price.toInt(),
                      ));
                      Get.snackbar(
                        "Added ✓", "$name added to cart",
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.green,
                        colorText: Colors.white,
                        duration: const Duration(seconds: 1),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text("Add to Cart",
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PROFILE PAGE  (improved)
// ─────────────────────────────────────────────
class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  final LoginController loginController = Get.find<LoginController>();
  final CartController cartController   = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final userData = loginController.userData;
      final name     = userData['name']  ?? "User";
      final email    = userData['email'] ?? "";
      final phone    = userData['phone'] ?? "—";

      return ListView(
        padding: EdgeInsets.zero,
        children: [
          // ── Header banner ──
          Container(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0EA5E9), Color(0xFF7C3AED)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white24,
                  backgroundImage: NetworkImage(
                    userData['avatar'] ??
                        userData['profile_pic'] ??
                        'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png',
                  ),
                ),
                const SizedBox(height: 14),
                Text(name,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Text(email, style: const TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),

          // ── Stats row ──
          Container(
            color: const Color(0xFF1A1A1A),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _statCard("Cart Items", cartController.totalItems.toString(), Icons.shopping_cart),
                _divider(),
                _statCard("User ID", "#${loginController.userId.value}", Icons.badge),
                _divider(),
                _statCard("Role", userData['role'] ?? "Buyer", Icons.person),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Info tiles ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Account Info",
                    style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                _infoTile(Icons.person, "Full Name", name),
                _infoTile(Icons.email, "Email", email),
                _infoTile(Icons.phone, "Phone", phone),

                const SizedBox(height: 24),
                const Text("Actions",
                    style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),

                // Order history button
                _actionTile(
                  icon: Icons.receipt_long,
                  label: "Order History",
                  color: Colors.cyanAccent,
                  onTap: () => Get.to(() => OrderHistoryScreen(
                        userId: loginController.userId.value)),
                ),

                const SizedBox(height: 10),

                // Logout
                _actionTile(
                  icon: Icons.logout,
                  label: "Logout",
                  color: Colors.redAccent,
                  onTap: () {
                    loginController.logout();
                    Get.offAllNamed('/login');
                  },
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.cyanAccent, size: 20),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ],
    );
  }

  Widget _divider() => Container(width: 1, height: 40, color: Colors.white12);

  Widget _infoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.cyanAccent, size: 20),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 14),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios, color: color, size: 14),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ORDER HISTORY SCREEN
// ─────────────────────────────────────────────
class OrderHistoryScreen extends StatefulWidget {
  final int userId;
  const OrderHistoryScreen({super.key, required this.userId});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  List<dynamic> orders = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    setState(() { isLoading = true; errorMessage = ''; });
    try {
      final response = await http.get(
        Uri.parse('ApiConfig.baseUrl/get_orders.php?user_id=\${widget.userId}'),
      ).timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);
      if (data['success'] == 1) {
        setState(() => orders = data['orders']);
      } else {
        setState(() => errorMessage = data['message']);
      }
    } catch (e) {
      setState(() => errorMessage = 'Failed to load orders: \$e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Delivered':  return Colors.green;
      case 'Processing': return Colors.orange;
      case 'Cancelled':  return Colors.red;
      default:           return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        title: const Text("Order History",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1A1A1A),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: fetchOrders,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
          : errorMessage.isNotEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off, color: Colors.grey, size: 64),
                      const SizedBox(height: 16),
                      Text(errorMessage, style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: fetchOrders,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent),
                        child: const Text("Retry", style: TextStyle(color: Colors.black)),
                      ),
                    ],
                  ),
                )
              : orders.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, color: Colors.grey, size: 64),
                  SizedBox(height: 16),
                  Text("No orders yet",
                      style: TextStyle(color: Colors.grey, fontSize: 16)),
                  SizedBox(height: 8),
                  Text("Your order history will appear here",
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(order['order_id'],
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _statusColor(order['status']).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(order['status'],
                                style: TextStyle(
                                    color: _statusColor(order['status']),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(order['date'],
                          style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 8),
                      ...List<Widget>.from(
                        (order['items'] as List).map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  const Icon(Icons.circle, size: 6, color: Colors.cyanAccent),
                                  const SizedBox(width: 8),
                                  Text(item,
                                      style: const TextStyle(color: Colors.white70, fontSize: 13)),
                                ],
                              ),
                            )),
                      ),
                      const Divider(color: Colors.white12, height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total",
                              style: TextStyle(color: Colors.grey, fontSize: 13)),
                          Text("KSh ${order['total']}",
                              style: const TextStyle(
                                  color: Colors.cyanAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// ─────────────────────────────────────────────
// SETTINGS PAGE  (working toggles)
// ─────────────────────────────────────────────
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool darkMode     = true;
  bool notifications = true;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 10),

        // ── Appearance section ──
        _sectionLabel("Appearance"),
        _settingsTile(
          icon: darkMode ? Icons.dark_mode : Icons.light_mode,
          title: "Dark Mode",
          subtitle: darkMode ? "Dark theme enabled" : "Light theme enabled",
          trailing: Switch(
            value: darkMode,
            activeThumbColor: Colors.cyanAccent,
            onChanged: (val) {
              setState(() => darkMode = val);
              Get.changeThemeMode(val ? ThemeMode.dark : ThemeMode.light);
              Get.snackbar(
                val ? "Dark Mode On" : "Light Mode On",
                val ? "Switched to dark theme" : "Switched to light theme",
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 1),
              );
            },
          ),
        ),

        // ── Notifications section ──
        _sectionLabel("Notifications"),
        _settingsTile(
          icon: notifications ? Icons.notifications_active : Icons.notifications_off,
          title: "Push Notifications",
          subtitle: notifications ? "You'll receive alerts" : "Notifications muted",
          trailing: Switch(
            value: notifications,
            activeThumbColor: Colors.cyanAccent,
            onChanged: (val) {
              setState(() => notifications = val);
              Get.snackbar(
                val ? "Notifications On" : "Notifications Off",
                val ? "You'll receive push notifications" : "Notifications have been muted",
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 1),
              );
            },
          ),
        ),

        // ── Cart section ──
        _sectionLabel("Cart"),
        _settingsTile(
          icon: Icons.shopping_cart,
          title: "Cart Items",
          subtitle: "Items currently in cart",
          trailing: Obx(() {
            final c = Get.find<CartController>();
            return Text("${c.totalItems} items",
                style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold));
          }),
          onTap: () => Get.snackbar(
            "Cart", "Go to Home tab to add items",
            snackPosition: SnackPosition.BOTTOM,
          ),
        ),

        // ── Account section ──
        _sectionLabel("Account"),
        _settingsTile(
          icon: Icons.receipt_long,
          title: "Order History",
          subtitle: "View your past orders",
          trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
          onTap: () {
            final userId = Get.find<LoginController>().userId.value;
            Get.to(() => OrderHistoryScreen(userId: userId));
          },
        ),
        _settingsTile(
          icon: Icons.logout,
          iconColor: Colors.redAccent,
          title: "Logout",
          subtitle: "Sign out of your account",
          titleColor: Colors.redAccent,
          onTap: () {
            Get.find<LoginController>().logout();
            Get.offAllNamed('/login');
          },
        ),

        const SizedBox(height: 30),

        // ── App version ──
        Center(
          child: Column(
            children: [
              const Text("Gadget Store",
                  style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              const Text("Version 1.0.0",
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 4),
              Text("Built with Flutter ❤️",
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 11)),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 0, 8),
      child: Text(label.toUpperCase(),
          style: const TextStyle(
              color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    String subtitle = '',
    Color iconColor = Colors.cyanAccent,
    Color titleColor = Colors.white,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(title, style: TextStyle(color: titleColor, fontWeight: FontWeight.w600)),
        subtitle: subtitle.isNotEmpty
            ? Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12))
            : null,
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
