import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/session_controller.dart';

class LoginView extends StatelessWidget {
  LoginView({super.key});

  // controller (already existing in app via binding / Get.put)
  final SessionController session = Get.find<SessionController>();

  // text controllers
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();

  // ui state
  final RxBool showPassword = false.obs;

  // admin creds (as-is)
  static const String adminEmail = "nikitamachale7@gmail.com";
  static const String adminPassword = "Nik123";

  // USER LOGIN (NO CHANGE)
  void loginUser() {
    session.login(
      emailCtrl.text.trim(),
      passCtrl.text.trim(),
    );
  }

  // ADMIN LOGIN (NO CHANGE)
  void loginAdmin() {
    final String email = emailCtrl.text.trim().toLowerCase();
    final String password = passCtrl.text.trim();

    if (email != adminEmail.toLowerCase()) {
      Get.snackbar(
        "Admin Not Found",
        "This email is not registered as admin",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (password != adminPassword) {
      Get.snackbar(
        "Access Denied",
        "Invalid admin password",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    session.loginAdmin(adminEmail, adminPassword);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0F2027),
                Color(0xFF203A43),
                Color(0xFF2C5364),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.85, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) {
                  return Transform.scale(scale: scale, child: child);
                },
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 600),
                  opacity: 1,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 420),
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: const [
                        BoxShadow(
                          blurRadius: 35,
                          offset: Offset(0, 18),
                          color: Colors.black26,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [

                        // ================= LOGO =================
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.9, end: 1),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutBack,
                          builder: (context, scale, child) {
                            return Transform.scale(
                              scale: scale,
                              child: child,
                            );
                          },
                          child: const Center(
                            child: CircleAvatar(
                              radius: 40,
                              backgroundColor: Color(0xFF2874F0),
                              child: Icon(
                                Icons.shopping_bag_outlined,
                                size: 38,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        Text(
                          "QuickBasket 🛒",
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          "Sign in to manage your shopping",
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: Colors.black54),
                        ),

                        const SizedBox(height: 32),

                        // ================= EMAIL =================
                        TextField(
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: "Email 📧",
                            prefixIcon:
                                const Icon(Icons.email_outlined),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // ================= PASSWORD =================
                        Obx(
                          () => TextField(
                            controller: passCtrl,
                            obscureText: !showPassword.value,
                            decoration: InputDecoration(
                              labelText: "Password 🔒",
                              prefixIcon:
                                  const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  showPassword.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                                onPressed: () =>
                                    showPassword.toggle(),
                              ),
                              filled: true,
                              fillColor: Colors.grey.shade100,
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        // ================= USER LOGIN =================
                        SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFF2874F0),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(16),
                              ),
                              elevation: 6,
                            ),
                            onPressed: loginUser,
                            child: const Text(
                              "Login 🚀",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // ================= ADMIN LOGIN =================
                        SizedBox(
                          height: 54,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                  color: Color(0xFF2874F0)),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: loginAdmin,
                            child: const Text(
                              "Login as Admin 👨‍💼",
                              style: TextStyle(
                                fontSize: 15,
                                color: Color(0xFF2874F0),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        TextButton(
                          onPressed: () =>
                              Get.toNamed("/signup"),
                          child: const Text(
                            "Create new account ✨",
                            style: TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}