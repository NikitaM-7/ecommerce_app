import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../controllers/product_controller.dart';
import '../../controllers/orders_controller.dart';
import '../../controllers/session_controller.dart';
import '../../controllers/theme_controller.dart';

import 'widgets/admin_kpi_card.dart';
import 'widgets/admin_analytics_chart.dart';
import 'widgets/revenue_trend_chart.dart';
import 'widgets/order_status_analytics.dart';
import 'widgets/top_products_widget.dart';

class AdminDashboardView extends StatelessWidget {
  AdminDashboardView({super.key});

  final ProductController products = Get.find<ProductController>();
  final OrdersController orders = Get.find<OrdersController>();
  final SessionController session = Get.find<SessionController>();
  final ThemeController themeCtrl = Get.find<ThemeController>();

  // ================= BANNER STATE (ADMIN ONLY) =================
  final ImagePicker _picker = ImagePicker();
  final RxList<File> banners = <File>[].obs;

  Future<void> addBanner() async {
    final XFile? image =
        await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      banners.add(File(image.path));
    }
  }

  void removeBanner(int index) {
    banners.removeAt(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F3F6),

      appBar: AppBar(
        backgroundColor: const Color(0xFF2874F0),
        elevation: 0,
        title: const Text(
          "🛒 Admin Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                themeCtrl.isDark.value
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: Colors.white,
              ),
              onPressed: themeCtrl.toggleTheme,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              session.logout();
              Get.offAllNamed("/login");
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ================= KPI =================
            Obx(
              () => Row(
                children: [
                  Expanded(
                    child: AdminKpiCard(
                      title: "📦 Products",
                      value: products.products.length.toString(),
                      icon: Icons.inventory_2_outlined,
                      color: const Color(0xFF2874F0),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AdminKpiCard(
                      title: "🛒 Orders",
                      value: orders.adminTotalOrders.toString(),
                      icon: Icons.shopping_cart_outlined,
                      color: const Color(0xFFFB641B),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ================= BANNER SECTION (ADMIN ONLY) =================
            _sectionTitle("🖼️ Homepage Banners"),
            const SizedBox(height: 10),

            Container(
              decoration: _cardBox(),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [

                  // ADD BUTTON
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Manage Banners",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        onPressed: addBanner,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // BANNER LIST
                  Obx(
                    () => banners.isEmpty
                        ? const Text("No banners added")
                        : SizedBox(
                            height: 160,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: banners.length,
                              itemBuilder: (context, index) {
                                final File image = banners[index];
                                return Stack(
                                  children: [
                                    Container(
                                      width: 260,
                                      margin:
                                          const EdgeInsets.only(right: 12),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(16),
                                        image: DecorationImage(
                                          image: FileImage(image),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      right: 18,
                                      child: CircleAvatar(
                                        radius: 14,
                                        backgroundColor:
                                            Colors.black54,
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          icon: const Icon(
                                            Icons.close,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                          onPressed: () =>
                                              removeBanner(index),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ================= ANALYTICS =================
            _sectionTitle("📊 Order Analytics"),
            const SizedBox(height: 10),
            Container(
              decoration: _cardBox(),
              padding: const EdgeInsets.all(16),
              child: AdminAnalyticsChart(),
            ),

            const SizedBox(height: 24),

            _sectionTitle("📈 Revenue Trend"),
            const SizedBox(height: 10),
            Container(
              decoration: _cardBox(),
              padding: const EdgeInsets.all(16),
              child: RevenueTrendChart(),
            ),

            const SizedBox(height: 24),

            Container(
              decoration: _cardBox(),
              padding: const EdgeInsets.all(16),
              child: OrderStatusAnalytics(),
            ),

            const SizedBox(height: 24),

            Container(
              decoration: _cardBox(),
              padding: const EdgeInsets.all(16),
              child: TopProductsWidget(),
            ),
          ],
        ),
      ),
    );
  }

  // ================= UI HELPERS =================

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  BoxDecoration _cardBox() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 10,
          offset: Offset(0, 5),
        )
      ],
    );
  }
}