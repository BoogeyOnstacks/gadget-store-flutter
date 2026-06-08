import 'package:flutter/material.dart';
import '../screens/Apiconfig.signupscreen.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Form(
          key: _formKey,
          child: Signupscreen(), // your UI from signupscreen.dart
        ),
      ),
    );
  }
}
