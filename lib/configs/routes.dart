import 'package:get/get.dart';
import '../views/screens/Apiconfig.loginscreen.dart';
import '../views/pages/signup_page.dart';

final List<GetPage> routes = [
  GetPage(name: '/login', page: () => LoginScreen()),
  GetPage(name: '/signup', page: () => SignUpPage()),
];
