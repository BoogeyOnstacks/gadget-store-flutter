import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_1/controllers/cart_controller.dart';
import 'package:flutter_application_1/controllers/login_controller.dart'; // Add this import

class CartScreen extends StatelessWidget {
  final int userId;
  
  CartScreen({super.key, required this.userId}) {
    // ✅ ADD VALIDATION IN CONSTRUCTOR
    print('=== CART SCREEN CREATED ===');
    print('User ID passed to CartScreen: $userId');
    
    // Validate immediately
    if (userId <= 0) {
      print('❌ ERROR: Invalid user ID in CartScreen constructor');
      
      // Show error and redirect
      Future.delayed(Duration.zero, () {
        Get.snackbar(
          "Session Error",
          "Please login again",
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        Get.back(); // Go back from cart
        Get.toNamed('/login'); // Go to login
      });
    }
  }

  final CartController cartController = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    final loginController = Get.find<LoginController>();
    
    // ✅ ADD SAFETY CHECK IN BUILD METHOD TOO
    if (userId <= 0 || !loginController.isLoggedIn.value) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Cart Error"),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 20),
              const Text(
                "Your session has expired",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 10),
              Text(
                "User ID: $userId",
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  loginController.logout();
                  Get.offAllNamed('/login');
                },
                child: const Text("Go to Login"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Cart"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () {
              cartController.debugUserCheck();
              Get.snackbar(
                "Debug Info",
                "User ID: $userId\nItems: ${cartController.items.length}",
                duration: const Duration(seconds: 2),
              );
            },
          ),
          Obx(() => Padding(
                padding: const EdgeInsets.all(8.0),
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    const Icon(Icons.shopping_cart, size: 30),
                    if (cartController.totalItems > 0)
                      CircleAvatar(
                        radius: 8,
                        backgroundColor: Colors.red,
                        child: Text(
                          cartController.totalItems.toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              )),
        ],
      ),
      body: Obx(() {
        if (cartController.items.isEmpty) {
          return const Center(
            child: Text(
              "Your cart is empty",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          );
        }

        return Column(
          children: [
            // Cart items list
            Expanded(
              child: ListView.builder(
                itemCount: cartController.items.length,
                itemBuilder: (context, index) {
                  final item = cartController.items[index];
                  return CartItemCard(
                    item: item,
                    cartController: cartController,
                  );
                },
              ),
            ),
            
            // Checkout section
            _buildCheckoutSection(),
          ],
        );
      }),
    );
  }

  Widget _buildCheckoutSection() {
    final loginController = Get.find<LoginController>();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2E2E2E),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          // Total price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total:",
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Obx(() => Text(
                "KSh ${cartController.total.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.lightGreenAccent,
                  fontWeight: FontWeight.bold,
                ),
              )),
            ],
          ),
          const SizedBox(height: 16),
          
          // Debug info
          Text(
            "User ID: $userId | Logged in: ${loginController.isLoggedIn.value}",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 8),
          
          // Place order button
          ElevatedButton(
            onPressed: cartController.items.isEmpty
                ? null
                : () async {
                    print('=== PLACE ORDER BUTTON CLICKED ===');
                    print('Current user ID from login controller: ${loginController.userId.value}');
                    
                    // Use the userId from login controller, not the one passed to constructor
                    final currentUserId = loginController.userId.value;
                    
                    if (currentUserId <= 0) {
                      Get.snackbar(
                        "Login Error",
                        "Please login again",
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      loginController.logout();
                      Get.offAllNamed('/login');
                      return;
                    }
                    
                    try {
                      await cartController.placeOrder(currentUserId);
                    } catch (e) {
                      Get.snackbar(
                        "Order Error",
                        "Failed to place order: $e",
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                    }
                  },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text(
              "Place Order",
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
      ),
    );
  }
}

// Cart item widget
class CartItemCard extends StatelessWidget {
  final CartItem item;
  final CartController cartController;

  const CartItemCard({
    super.key,
    required this.item,
    required this.cartController,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF2E2E2E),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blueAccent,
          child: Obx(() => Text(
            item.quantity.value.toString(),
            style: const TextStyle(color: Colors.white),
          )),
        ),
        title: Text(
          item.name,
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          "KSh ${item.price}",
          style: const TextStyle(color: Colors.grey),
        ),
        trailing: SizedBox(
          width: 120,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Decrease quantity button
              IconButton(
                icon: const Icon(Icons.remove, color: Colors.redAccent),
                onPressed: () {
                  cartController.decrementQuantity(item.gadgetId);
                },
              ),
              
              // Quantity display
              Obx(() => Text(
                item.quantity.value.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              )),
              
              // Increase quantity button
              IconButton(
                icon: const Icon(Icons.add, color: Colors.greenAccent),
                onPressed: () {
                  cartController.incrementQuantity(item.gadgetId);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}