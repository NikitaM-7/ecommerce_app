import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/orders_controller.dart';

class TopProductsWidget extends StatelessWidget {
  TopProductsWidget({super.key});

  final OrdersController orders = Get.find<OrdersController>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      final list = orders.adminTopProducts;

      // ---------- EMPTY STATE ----------
      if (list.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                blurRadius: 12,
                color: Colors.black.withOpacity(isDark ? 0.4 : 0.06),
              ),
            ],
          ),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.star_border, size: 48, color: cs.onSurfaceVariant),
                const SizedBox(height: 8),
                Text(
                  "No sales data yet",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      // ---------- TOP PRODUCTS LIST ----------
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              blurRadius: 12,
              color: Colors.black.withOpacity(isDark ? 0.4 : 0.06),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Top Selling Products",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...list.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: entry.value.toDouble()),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, val, _) => Row(
                    children: [
                      // ---------- PRODUCT NAME ----------
                      Expanded(
                        child: Text(
                          entry.key,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // ---------- SALES COUNT ----------
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color:
                              cs.primary.withOpacity(isDark ? 0.25 : 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${val.toInt()} sold",
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      );
    });
  }
}
