import 'package:get/get.dart';

class LoginController extends GetxController {
  var isLoggedIn = false.obs;
  var status = "Not logged in".obs;
  
  // ✅ ADD THESE NEW PROPERTIES
  var userId = 0.obs;
  var userData = <String, dynamic>{}.obs;
  
  void setIsloggedIn(bool value) {
    // ✅ Wrap in Future.microtask to prevent build-phase issues
    Future.microtask(() {
      isLoggedIn.value = value;
      status.value = value ? "Logged in" : "Not logged in";
      
      if (!value) {
        // Clear user data when logging out
        logout();
      }
    });
  }
  
  // ✅ FIXED METHOD: Set user data after successful login
  void setLoginData(Map<String, dynamic> data) {
    // ✅ Wrap in Future.microtask to prevent build-phase issues
    Future.microtask(() {
      userData.value = data;
      
      // Try to get user ID from different possible keys
      dynamic idValue = data['user_id'] ?? data['id'] ?? data['userId'] ?? 0;
      
      // Convert to int safely
      if (idValue is int) {
        userId.value = idValue;
      } else if (idValue is String) {
        userId.value = int.tryParse(idValue) ?? 0;
      } else {
        userId.value = 0;
      }
      
      // Set logged in status
      isLoggedIn.value = true;
      status.value = "Logged in";
      
      print('✅ LoginController: User ID set to ${userId.value}');
      print('✅ LoginController: User data keys: ${data.keys}');
      print('✅ LoginController: Raw ID value was: $idValue (type: ${idValue.runtimeType})');
    });
  }
  
  // ✅ NEW METHOD: Clear all user data
  void logout() {
    // ✅ Wrap in Future.microtask to prevent build-phase issues
    Future.microtask(() {
      userId.value = 0;
      userData.value = {};
      isLoggedIn.value = false;
      status.value = "Not logged in";
      
      print('✅ LoginController: User logged out');
    });
  }
  
  // ✅ HELPER METHOD: Get username
  String get username {
    return userData['username'] ?? userData['name'] ?? 'User';
  }
  
  // ✅ HELPER METHOD: Get email
  String get email {
    return userData['email'] ?? '';
  }
  
  // ✅ HELPER METHOD: Check if has valid user ID
  bool get hasValidUserId {
    return userId.value > 0;
  }
}