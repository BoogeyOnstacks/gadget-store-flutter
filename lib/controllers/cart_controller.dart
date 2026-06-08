import 'package:get/get.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/login_controller.dart'; // Keep this import

// Cart Item Model
class CartItem {
  final int gadgetId;
  final String name;
  final int price;
  final RxInt quantity; // Reactive quantity

  CartItem({
    required this.gadgetId,
    required this.name,
    required this.price,
    int quantity = 1,
  }) : quantity = quantity.obs;

  double get subtotal => price * quantity.value.toDouble();

  Map<String, dynamic> toJson() => {
        "gadget_id": gadgetId,
        "quantity": quantity.value,
        "subtotal": subtotal,
      };
}

// Cart Controller
class CartController extends GetxController {
  var items = <CartItem>[].obs;

  // Add a check in onInit
  @override
  void onInit() {
    super.onInit();
    print('CartController initialized');
    
    // Check user status
    try {
      final loginController = Get.find<LoginController>();
      print('Current user ID: ${loginController.userId.value}');
    } catch (e) {
      print('LoginController not found: $e');
    }
  }

  // Total price (reactive)
  double get total => items.fold(0, (sum, item) => sum + item.subtotal);

  // Total quantity
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity.value);

  // Add item to cart
  void addItem(CartItem item) {
    final existing = items.firstWhereOrNull((e) => e.gadgetId == item.gadgetId);
    if (existing != null) {
      existing.quantity.value += item.quantity.value;
    } else {
      items.add(item);
    }
  }

  // Remove item from cart
  void removeItem(int gadgetId) {
    items.removeWhere((e) => e.gadgetId == gadgetId);
  }

  // Increment quantity
  void incrementQuantity(int gadgetId) {
    final item = items.firstWhereOrNull((e) => e.gadgetId == gadgetId);
    if (item != null) item.quantity.value++;
  }

  // Decrement quantity
  void decrementQuantity(int gadgetId) {
    final item = items.firstWhereOrNull((e) => e.gadgetId == gadgetId);
    if (item != null) {
      if (item.quantity.value > 1) {
        item.quantity.value--;
      } else {
        removeItem(gadgetId);
      }
    }
  }

  // Clear cart
  void clear() {
    items.clear();
  }

  // Add this method to debug the issue
  void debugUserCheck() {
    try {
      final loginController = Get.find<LoginController>();
      
      print('=== DEBUG USER CHECK ===');
      print('Cart Controller user check:');
      print('Login Controller userId: ${loginController.userId.value}');
      print('Login Controller isLoggedIn: ${loginController.isLoggedIn.value}');
      print('Login Controller userData: ${loginController.userData}');
      print('Cart items: ${items.length}');
      
      if (loginController.userId.value <= 0) {
        print('❌ PROBLEM DETECTED: User ID is invalid!');
      } else {
        print('✅ User ID looks valid');
      }
    } catch (e) {
      print('Error getting login controller: $e');
    }
  }

  // Place order to PHP backend - UPDATED WITH DEBUG LOGGING
  Future<void> placeOrder(int userId) async {
    // ✅ ADD DEBUG LOGGING
    print('=== PLACE ORDER CALLED ===');
    print('User ID received: $userId');
    print('Cart items count: ${items.length}');
    print('Total amount: $total');
    
    if (items.isEmpty) {
      Get.snackbar("Cart Empty", "Add items to cart before placing order",
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    
    // ✅ IMPROVED CHECK WITH BETTER LOGGING
    if (userId <= 0) {
      print('❌ ERROR: Invalid user ID detected: $userId');
      Get.snackbar(
        "Login Error", 
        "Please login again to place order",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      
      // Force logout and redirect to login
      Future.delayed(const Duration(seconds: 1), () {
        try {
          final loginController = Get.find<LoginController>();
          loginController.logout();
          Get.offAllNamed('/login');
        } catch (e) {
          print('Error in logout: $e');
        }
      });
      return;
    }

    try {
      // ✅ LOG THE REQUEST DATA
      final requestData = {
        "user_id": userId,
        "total_amount": total,
        "items": items.map((e) => e.toJson()).toList(),
      };
      
      print('Sending order data: ${jsonEncode(requestData)}');
      
      final response = await http.post(
        Uri.parse("ApiConfig.baseUrl/place_order.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestData),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      final data = jsonDecode(response.body);

      if (data['success'] == 1) {
        clear();
        Get.snackbar(
          "Success", 
          "Order placed successfully",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          "Error", 
          data['message'] ?? "Failed to place order",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      print('❌ Exception during placeOrder: $e');
      Get.snackbar(
        "Error", 
        "Something went wrong: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}