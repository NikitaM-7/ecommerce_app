import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/orders_controller.dart';

class OrderStatusAnalytics extends StatelessWidget {
  OrderStatusAnalytics({super.key});

  final OrdersController orders = Get.find<OrdersController>();

  // ================= STATUS COLORS =================
  Color _statusColor(String status, ColorScheme cs) {
    switch (status) {
      case "Placed":
        return cs.primary;
      case "Packed":
        return Colors.orange;
      case "Shipped":
        return Colors.deepPurpleAccent;
      case "Delivered":
        return Colors.green;
      case "Cancelled":
        return cs.error;
      default:
        return cs.outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      final Map<String, int> map = orders.adminStatusCount;
      final int total = orders.adminTotalOrders;

      // ================= EMPTY STATE =================
      if (total == 0 || map.values.every((v) => v == 0)) {
        return _emptyState(theme, cs, isDark);
      }

      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              blurRadius: 18,
              offset: const Offset(0, 10),
              color: Colors.black.withOpacity(isDark ? 0.45 : 0.08),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- TITLE ----------
            Row(
              children: [
                Icon(Icons.pie_chart_outline, color: cs.primary),
                const SizedBox(width: 8),
                Text(
                  "Order Status Breakdown",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // ---------- STATUS BARS ----------
            ...map.entries.map((entry) {
              if (entry.value == 0) return const SizedBox.shrink();

              final color = _statusColor(entry.key, cs);
              final double progress = entry.value / total;

              return GestureDetector(
                onTap: () {
                  Get.snackbar(
                    entry.key,
                    "${entry.value} orders",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: color.withOpacity(0.9),
                    colorText: Colors.white,
                    margin: const EdgeInsets.all(12),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ---------- LABEL ----------
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            entry.key,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            "${entry.value}",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // ---------- ANIMATED PROGRESS ----------
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: progress),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return LinearProgressIndicator(
                              value: value.clamp(0.0, 1.0),
                              minHeight: 12,
                              backgroundColor:
                                  cs.surfaceVariant.withOpacity(isDark ? 0.35 : 0.9),
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(color),
                            );
                          },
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

  // ================= EMPTY STATE =================
  Widget _emptyState(ThemeData theme, ColorScheme cs, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.06),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.insights_outlined,
              size: 48, color: cs.onSurfaceVariant),
          const SizedBox(height: 10),
          Text(
            "No order status data",
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
