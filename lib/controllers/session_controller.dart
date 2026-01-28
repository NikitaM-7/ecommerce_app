import 'package:get/get.dart';
import '../models/user_model.dart';
import '../views/user/user_root_view.dart';

// 🔗 DEPENDENCIES
import 'cart_controller.dart';
import 'wishlist_controller.dart';

class SessionController extends GetxController {
  // ================= AUTH STATE =================
  final isLoggedIn = false.obs;
  final isAdmin = false.obs;

  // ================= USER STORAGE (OFFLINE) =================
  final users = <UserModel>[].obs;

  // ✅ CURRENT USER (REACTIVE & SAFE)
  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  // ================= SIGNUP =================
  void signup(String email, String password) {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      Get.snackbar("Error", "Email and password cannot be empty");
      return;
    }

    if (users.any((u) => u.email == email)) {
      Get.snackbar("Error", "User already exists");
      return;
    }

    users.add(UserModel(email: email, password: password));

    Get.snackbar("Success", "Account created successfully");
    Get.offAllNamed("/login");
  }

  // ================= USER LOGIN =================
  void login(String email, String password) {
    try {
      final user = users.firstWhere(
        (u) => u.email == email && u.password == password,
      );

      currentUser.value = user;
      isLoggedIn.value = true;
      isAdmin.value = false;

      Get.offAll(() => UserRootView());
    } catch (_) {
      Get.snackbar("Error", "Invalid email or password");
    }
  }

  // ================= ADMIN LOGIN =================
  void loginAdmin(String email, String password) {
    // (You can add real admin validation later)
    isLoggedIn.value = true;
    isAdmin.value = true;
    currentUser.value = null;

    Get.offAllNamed("/admin-dashboard");
  }

  // ================= LOGOUT (CRITICAL FIX) =================
  void logout() {
    // 🔐 CLEAR USER-SCOPED DATA
    if (Get.isRegistered<CartController>()) {
      Get.find<CartController>().clearOnLogout();
    }

    if (Get.isRegistered<WishlistController>()) {
      Get.find<WishlistController>().clearOnLogout();
    }

    // 🔄 RESET SESSION
    isLoggedIn.value = false;
    isAdmin.value = false;
    currentUser.value = null;

    Get.offAllNamed("/login");
  }
}
