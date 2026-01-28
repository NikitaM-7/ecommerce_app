import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/session_controller.dart';

class SignupView extends StatelessWidget {
  SignupView({super.key});

  final email = TextEditingController();
  final password = TextEditingController();
  final session = Get.find<SessionController>();

  final RxBool showPassword = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool showSuccess = false.obs;
  final RxInt strength = 0.obs; // 0 weak, 1 medium, 2 strong

  // UI-ONLY password strength check
  void checkStrength(String value) {
    if (value.length < 6) {
      strength.value = 0;
    } else if (value.length < 10) {
      strength.value = 1;
    } else {
      strength.value = 2;
    }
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
              child: Stack(
                alignment: Alignment.center,
                children: [

                  // ================= CARD =================
                  Container(
                    constraints: const BoxConstraints(maxWidth: 440),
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

                        // LOGO
                        const Center(
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: Color(0xFF2874F0),
                            child: Icon(
                              Icons.person_add_alt_1_outlined,
                              size: 38,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        Text(
                          "Create Account ✨",
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          "Join and start shopping smarter 🛒",
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: Colors.black54),
                        ),

                        const SizedBox(height: 32),

                        // EMAIL
                        TextField(
                          controller: email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: "Email 📧",
                            prefixIcon:
                                const Icon(Icons.email_outlined),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // PASSWORD
                        Obx(
                          () => TextField(
                            controller: password,
                            obscureText: !showPassword.value,
                            onChanged: checkStrength,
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

                        const SizedBox(height: 10),

                        // PASSWORD STRENGTH (UI ONLY)
                        Obx(
                          () => Row(
                            children: [
                              _strengthBar(
                                  active: strength.value >= 0,
                                  color: Colors.red),
                              _strengthBar(
                                  active: strength.value >= 1,
                                  color: Colors.orange),
                              _strengthBar(
                                  active: strength.value >= 2,
                                  color: Colors.green),
                              const SizedBox(width: 10),
                              Text(
                                strength.value == 0
                                    ? "Weak"
                                    : strength.value == 1
                                        ? "Medium"
                                        : "Strong",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: strength.value == 2
                                      ? Colors.green
                                      : strength.value == 1
                                          ? Colors.orange
                                          : Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // SIGNUP BUTTON
                        Obx(
                          () => SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFF2874F0),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: isLoading.value
                                  ? null
                                  : () {
                                      isLoading.value = true;

                                      // UI-only delay
                                      Future.delayed(
                                          const Duration(
                                              milliseconds: 900),
                                          () {
                                        isLoading.value = false;
                                        showSuccess.value = true;
                                      });

                                      // REAL LOGIC (UNCHANGED)
                                      session.signup(
                                        email.text,
                                        password.text,
                                      );
                                    },
                              child: isLoading.value
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    )
                                  : const Text(
                                      "Create Account 🚀",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        TextButton(
                          onPressed: () => Get.back(),
                          child: const Text(
                            "Already have an account? Login 🔐",
                            style: TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ================= SUCCESS TICK =================
                  Obx(
                    () => showSuccess.value
                        ? Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(
                                  blurRadius: 30,
                                  color: Colors.black26,
                                )
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 90,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // UI helper
  Widget _strengthBar({required bool active, required Color color}) {
    return Expanded(
      child: Container(
        height: 5,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: active ? color : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}