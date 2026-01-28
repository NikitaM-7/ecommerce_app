import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/product_controller.dart';
import '../../controllers/theme_controller.dart';

class UserHomeView extends StatelessWidget {
  UserHomeView({super.key});

  final products = Get.find<ProductController>();
  final theme = Get.find<ThemeController>();

  // ================= SAFE IMAGE LOADER =================
  Widget _productImage(String path) {
    if (path.isEmpty) return _placeholder();

    if (path.startsWith("assets/")) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      color: Colors.grey.withOpacity(0.15),
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 36,
          color: Colors.grey,
        ),
      ),
    );
  }

  // ================= BADGE =================
  Widget _badge(String text, Color color) {
    return Positioned(
      top: 10,
      left: 10,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final isDark = themeData.brightness == Brightness.dark;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // ================= TOP BAR =================
          SliverAppBar(
            pinned: true,
            elevation: 0,
            backgroundColor: themeData.scaffoldBackgroundColor,
            toolbarHeight: 72,
            title: TextField(
              onChanged: products.updateSearch,
              decoration: InputDecoration(
                hintText: "Search products",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: isDark
                    ? Colors.white.withOpacity(0.06)
                    : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            actions: [
              // 🌙 THEME TOGGLE
              Obx(() => IconButton(
                    icon: Icon(
                      theme.isDark.value
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                    ),
                    onPressed: theme.toggleTheme,
                  )),
            ],
          ),

          // ================= CATEGORY CHIPS =================
          SliverToBoxAdapter(
            child: Obx(() {
              if (products.categories.length <= 1) {
                return const SizedBox.shrink();
              }

              return SizedBox(
                height: 52,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: products.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final category = products.categories[index];
                    final isSelected =
                        category == products.selectedCategory.value;

                    return ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      selectedColor: themeData.primaryColor,
                      backgroundColor: isDark
                          ? Colors.white.withOpacity(0.06)
                          : const Color(0xFFF1F5F9),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : null,
                        fontWeight: FontWeight.w500,
                      ),
                      onSelected: (_) => products.selectCategory(category),
                    );
                  },
                ),
              );
            }),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // ================= PRODUCT GRID =================
          Obx(() {
            final list = products.filteredProducts;

            if (list.isEmpty) {
              return const SliverFillRemaining(
                child: Center(
                  child: Text(
                    "No products found",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              );
            }

            return SliverPadding(
              padding: const EdgeInsets.all(12),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (_, index) {
                    final p = list[index];
                    final isOut = p.stock == 0;
                    final isLow = p.stock > 0 && p.stock <= 3;

                    return GestureDetector(
                      onTap: isOut
                          ? null
                          : () => Get.toNamed("/product", arguments: p),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 300),
                        builder: (_, value, child) {
                          return Opacity(
                            opacity: value * (isOut ? 0.45 : 1),
                            child: Transform.translate(
                              offset: Offset(0, (1 - value) * 14),
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: themeData.cardColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 12,
                                color: Colors.black.withOpacity(0.08),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ---------- IMAGE ----------
                              Expanded(
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(16),
                                      ),
                                      child: Hero(
                                        tag: "product-${p.id}",
                                        child: _productImage(p.imagePath),
                                      ),
                                    ),
                                    if (isOut)
                                      _badge("OUT OF STOCK", Colors.redAccent),
                                    if (isLow)
                                      _badge(
                                        "ONLY ${p.stock} LEFT",
                                        Colors.orangeAccent,
                                      ),
                                  ],
                                ),
                              ),

                              // ---------- DETAILS ----------
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      "₹${p.price}",
                                      style: TextStyle(
                                        color: themeData.primaryColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: list.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.7,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
