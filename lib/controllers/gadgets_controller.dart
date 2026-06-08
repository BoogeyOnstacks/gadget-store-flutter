import 'package:get/get.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class GadgetsController extends GetxController {
  var gadgetsList = [].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    fetchGadgets();
    super.onInit();
  }

  Future<void> fetchGadgets() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await http
          .get(Uri.parse('ApiConfig.baseUrl/get_gadgets.php'))
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (data['success'] == 1) {
        gadgetsList.value = data['gadgets'];
      } else {
        errorMessage.value = data['message'];
      }
    } catch (e) {
      errorMessage.value = 'Failed to load gadgets: $e';
    } finally {
      isLoading.value = false;
    }
  }
}