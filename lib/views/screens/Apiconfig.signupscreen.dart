import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class Signupscreen extends StatefulWidget {
  const Signupscreen({super.key});

  @override
  State<Signupscreen> createState() => _SignupscreenState();
}

class _SignupscreenState extends State<Signupscreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final firstNameController = TextEditingController();
  final secondNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  Widget buildTextField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    bool isPassword = false,
    bool isConfirm = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        obscureText: isPassword
            ? (isConfirm ? _obscureConfirmPassword : _obscurePassword)
            : false,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.blueAccent),
          filled: true,
          fillColor: const Color(0xFF1D1D1D),
          prefixIcon: Icon(icon, color: Colors.blueAccent),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    (isConfirm ? _obscureConfirmPassword : _obscurePassword)
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: Colors.blueAccent,
                  ),
                  onPressed: () {
                    setState(() {
                      if (isConfirm) {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      } else {
                        _obscurePassword = !_obscurePassword;
                      }
                    });
                  },
                )
              : null,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }

          if (label.toLowerCase().contains('email')) {
            final emailRegex =
                RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
            if (!emailRegex.hasMatch(value)) {
              return 'Enter a valid email';
            }
          }

          if (isConfirm && value != passwordController.text) {
            return 'Passwords do not match';
          }

          return null;
        },
      ),
    );
  }

  Future<void> _handleSignup() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final name =
            '${firstNameController.text} ${secondNameController.text}';

        final response = await http
            .post(
              Uri.parse(
                  'ApiConfig.baseUrl/add_user.php'), // ✅ FIXED URL
              body: {
                'name': name,
                'email': emailController.text,
                'password': passwordController.text,
                'phone': phoneController.text,
                'role': 'buyer',
              },
            )
            .timeout(const Duration(seconds: 10));

        final data = jsonDecode(response.body);

        if (data['success'] == 1) {
          Get.snackbar(
            "Success",
            data['message'],
            colorText: Colors.white,
            backgroundColor: Colors.green,
            snackPosition: SnackPosition.BOTTOM,
          );

          _clearFields();

          Future.delayed(const Duration(seconds: 2), () {
            Get.offNamed('/login');
          });
        } else {
          Get.snackbar(
            "Error",
            data['message'] ?? "Something went wrong",
            colorText: Colors.white,
            backgroundColor: Colors.red,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } catch (e) {
        Get.snackbar(
          "Connection Error",
          "Please check your internet connection",
          colorText: Colors.white,
          backgroundColor: Colors.red,
          snackPosition: SnackPosition.BOTTOM,
        );
        print('Signup error: $e');
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _clearFields() {
    firstNameController.clear();
    secondNameController.clear();
    emailController.clear();
    phoneController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        title: const Text("Create Account"),
        backgroundColor: const Color(0xFF111111),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(22.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 10),
                const Text(
                  "Join Gadget Store",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Sign up to unlock the latest deals and updates.",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),

                buildTextField(
                  controller: firstNameController,
                  icon: Icons.person,
                  label: "First Name",
                ),
                buildTextField(
                  controller: secondNameController,
                  icon: Icons.person_outline,
                  label: "Second Name",
                ),
                buildTextField(
                  controller: emailController,
                  icon: Icons.email_outlined,
                  label: "Email",
                ),
                buildTextField(
                  controller: phoneController,
                  icon: Icons.phone_android,
                  label: "Phone Number",
                ),
                buildTextField(
                  controller: passwordController,
                  icon: Icons.lock,
                  label: "Password",
                  isPassword: true,
                ),
                buildTextField(
                  controller: confirmPasswordController,
                  icon: Icons.lock_outline,
                  label: "Confirm Password",
                  isPassword: true,
                  isConfirm: true,
                ),

                const SizedBox(height: 25),

                SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: _isLoading ? null : _handleSignup,
                    child: _isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white)
                        : const Text(
                            "SIGN UP",
                            style: TextStyle(
                              fontSize: 18,
                              letterSpacing: 1,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already have an account?",
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: _isLoading
                          ? null
                          : () => Get.offNamed('/login'),
                      child: Text(
                        "Login",
                        style: TextStyle(
                          color: _isLoading
                              ? Colors.grey
                              : Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
