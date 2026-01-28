import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/orders_controller.dart';
import 'admin_order_detail_view.dart';

class AdminOrdersView extends StatelessWidget {
  AdminOrdersView({super.key});

  final OrdersController orders = Get.find<OrdersController>();

  // ================= STATUS HELPERS =================

  Color _statusColor(String status, ColorScheme cs) {
    switch (status) {
      case "Delivered":
        return Colors.green;
      case "Cancelled":
        return cs.error;
      case "Shipped":
        return Colors.purple;
      case "Packed":
        return Colors.orange;
      case "Placed":
        return cs.primary;
      default:
        return cs.outline;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case "Delivered":
        return Icons.check_circle_outline;
      case "Cancelled":
        return Icons.cancel_outlined;
      case "Shipped":
        return Icons.local_shipping_outlined;
      case "Packed":
        return Icons.inventory_2_outlined;
      default:
        return Icons.schedule_outlined;
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("All Orders"),
      ),
      body: Obx(() {
        final list = orders.orders;

        if (list.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  size: 64,
                  color: cs.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  "No orders yet",
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            // placeholder for future API sync
            await Future.delayed(const Duration(milliseconds: 600));
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (_, index) {
              final o = list[index];
              final color = _statusColor(o.status, cs);

              return GestureDetector(
                onTap: () {
                  Get.to(() => AdminOrderDetailView(order: o));
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 12,
                        color: Colors.black.withOpacity(
                          theme.brightness == Brightness.dark ? 0.4 : 0.08,
                        ),
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // ================= STATUS STRIP =================
                      Container(
                        width: 6,
                        height: 120,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(18),
                          ),
                        ),
                      ),

                      // ================= CONTENT =================
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ---------- TOP ROW ----------
                              Row(
                                children: [
                                  Icon(
                                    _statusIcon(o.status),
                                    color: color,
                                    size: 26,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      "₹${o.total.toStringAsFixed(2)}",
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              // ---------- STATUS CHIP ----------
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  o.status,
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // ---------- META ----------
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Items: ${o.items.length}",
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  Text(
                                    o.paymentMethod,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 6),

                              // ---------- USER ----------
                              Text(
                                o.userEmail,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                              ),

                              const SizedBox(height: 4),

                              // ---------- ORDER ID ----------
                              Text(
                                "Order ID: ${o.id.substring(0, 8)}",
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: cs.outline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
