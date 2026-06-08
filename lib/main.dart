import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/gadgets_controller.dart';
import 'package:get/get.dart';
import 'package:flutter_application_1/controllers/cart_controller.dart';
import 'package:flutter_application_1/controllers/login_controller.dart'; // ✅ Add this
import 'package:flutter_application_1/views/screens/Apiconfig.loginscreen.dart';
import 'package:flutter_application_1/views/screens/dashboard_screen.dart' as dashboard;
import 'package:flutter_application_1/views/screens/Apiconfig.signupscreen.dart';

void main() {
  // ✅ Register controllers globally
  Get.put(CartController());
  Get.put(LoginController()); // ✅ Add LoginController here too
  Get.put(GadgetsController()); // add this line

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gadget Store',
      theme: ThemeData(
        primarySwatch: Colors.cyan,
        scaffoldBackgroundColor: Colors.grey[100],
        fontFamily: 'Roboto',
      ),
      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/signup', page: () => const Signupscreen()),
        
        // ✅ FIXED: DashboardScreen no longer needs userData parameter
        GetPage(name: '/dashboard', page: () => const dashboard.DashboardScreen()),
        
        // ✅ Add cart route (optional but recommended)
        GetPage(name: '/cart', page: () {
          // You'll need to import CartScreen
          // return CartScreen(userId: Get.find<LoginController>().userId.value);
          return const Placeholder(); // Replace with your CartScreen
        }),
      ],
    );
  }
}