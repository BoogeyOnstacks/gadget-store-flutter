import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/login_controller.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isLoading = false;
  String _errorMessage = '';
  
  // ✅ LOCAL LoginController instance (no global)
  late final LoginController loginController;

  @override
  void initState() {
    super.initState();
    // ✅ Get controller instance in initState
    loginController = Get.find<LoginController>();
    
    // ❌ REMOVED: loginController.logout() from here
    
    // ✅ Test connection AFTER build is complete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Clear any previous login state SAFELY after build
      loginController.logout();
      _testBackendConnection();
    });
  }

  Future<void> _handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    // Clear previous errors
    setState(() => _errorMessage = '');

    // Validation
    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = "Please fill in all fields");
      return;
    }

    if (!email.contains('@')) {
      setState(() => _errorMessage = "Please enter a valid email");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse('ApiConfig.baseUrl/login.php');
      
      debugPrint('=== LOGIN ATTEMPT ===');
      debugPrint('Email: $email');

      final response = await http.post(
        url,
        body: {
          "email": email,
          "password": password,
        },
      ).timeout(const Duration(seconds: 10));

      debugPrint('Response Status: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      final data = jsonDecode(response.body);
      
      if (data['success'] == 1) {
        // Get user data
        final userData = data['user'] ?? {
          'user_id': data['user_id'] ?? 0,
          'name': data['name'] ?? 'User',
          'email': data['email'] ?? email,
          'phone': data['phone'] ?? '',
          'role': data['role'] ?? 'buyer',
        };
        
        // Store in controller
        loginController.setLoginData(userData);
        
        debugPrint('✅ Login Successful! User ID: ${loginController.userId.value}');
        
        // Clear fields
        emailController.clear();
        passwordController.clear();
        
        // Navigate to dashboard
        Future.microtask(() {
          Get.offAllNamed('/dashboard');
        });
        
      } else {
        loginController.logout();
        final errorMsg = data['message'] ?? "Invalid credentials";
        setState(() => _errorMessage = errorMsg);
        
        Get.snackbar(
          "Login Failed",
          errorMsg,
          colorText: Colors.white,
          backgroundColor: Colors.red,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on http.ClientException catch (e) {
      setState(() => _errorMessage = "Cannot connect to server");
      debugPrint('❌ Network Error: $e');
      
      Get.snackbar(
        "Connection Error",
        "Check server connection",
        colorText: Colors.white,
        backgroundColor: Colors.orange,
      );
    } catch (e) {
      setState(() => _errorMessage = "Error: $e");
      debugPrint('Login Error: $e');
      
      Get.snackbar(
        "Error",
        "Something went wrong",
        colorText: Colors.white,
        backgroundColor: Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _testBackendConnection() async {
    debugPrint(' Testing backend connection...');
    try {
      final response = await http.get(
        Uri.parse('ApiConfig.baseUrl/login.php'),
      ).timeout(const Duration(seconds: 5));
      debugPrint('Backend status: ${response.statusCode}');
    } catch (e) {
      debugPrint(' Cannot connect to backend: $e');
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1D),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // TITLE
                  const Text(
                    "Login to Gadget Store",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Enter your credentials",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ERROR MESSAGE
                  if (_errorMessage.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: .2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.red),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _errorMessage,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // EMAIL FIELD
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF29292E),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TextField(
                      controller: emailController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.email, color: Color(0xFF7A2BBE)),
                        hintText: "Email address",
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // PASSWORD FIELD
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF29292E),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TextField(
                      controller: passwordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.lock, color: Color(0xFF7A2BBE)),
                        hintText: "Password",
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                      ),
                      onSubmitted: (_) {
                        if (!_isLoading) {
                          _handleLogin();
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 35),

                  // LOGIN BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7A2BBE),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 8,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              "LOGIN",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // SIGNUP LINK
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account?", style: TextStyle(color: Colors.white70)),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _isLoading ? null : () => Get.toNamed('/signup'),
                        child: const Text(
                          "Sign Up",
                          style: TextStyle(
                            color: Color(0xFF7A2BBE),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // DEBUG INFO - FIXED VERSION (Non-reactive)
                  if (kDebugMode) ...[
                    const SizedBox(height: 30),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey),
                      ),
                      child: Builder(
                        builder: (context) {
                          return Column(
                            children: [
                              const Text(
                                "Debug Info",
                                style: TextStyle(color: Color.fromARGB(255, 32, 9, 234), fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Status: ${loginController.status.value}",
                                style: const TextStyle(color: Colors.white),
                              ),
                              Text(
                                "User ID: ${loginController.userId.value}",
                                style: const TextStyle(color: Colors.white),
                              ),
                              Text(
                                "Valid ID: ${loginController.hasValidUserId ? 'YES' : 'NO'}",
                                style: TextStyle(
                                  color: loginController.hasValidUserId ? Colors.green : Colors.red,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}