import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/order_model.dart';
import '../../controllers/orders_controller.dart';

class AdminOrderDetailView extends StatelessWidget {
  final OrderModel order;

  AdminOrderDetailView({super.key, required this.order});

  final orders = Get.find<OrdersController>();

  static const steps = [
    "Placed",
    "Packed",
    "Shipped",
    "Delivered",
  ];

  @override
  Widget build(BuildContext context) {
    final isCancelled = order.status == "Cancelled";
    final canCancel = order.status == "Placed" || order.status == "Packed";

    final currentStep = isCancelled ? -1 : steps.indexOf(order.status);

    return Scaffold(
      appBar: AppBar(title: const Text("Order Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= SUMMARY =================
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Order Summary",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text("Total: ₹${order.total}"),
                  Text("Payment: ${order.paymentMethod}"),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ================= STATUS TIMELINE =================
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Order Status",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(steps.length, (index) {
                    final completed = !isCancelled && index <= currentStep;

                    return Row(
                      children: [
                        Icon(
                          completed
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: completed ? Colors.green : Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Text(steps[index]),
                      ],
                    );
                  }),
                  if (isCancelled)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        "Order Cancelled",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ================= UPDATE STATUS =================
            if (!isCancelled)
              _card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Update Status",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: order.status,
                      decoration:
                          const InputDecoration(border: OutlineInputBorder()),
                      items: steps
                          .where((s) =>
                              steps.indexOf(s) >= steps.indexOf(order.status))
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          orders.updateStatus(order.id, v);
                        }
                      },
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // ================= ADMIN CANCEL ORDER =================
            if (canCancel && !isCancelled)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Get.dialog(
                      AlertDialog(
                        title: const Text("Cancel Order"),
                        content: const Text(
                          "Are you sure you want to cancel this order?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: Get.back,
                            child: const Text("No"),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              orders.cancelOrder(order.id);
                              Get.back(); // dialog
                              Get.back(); // detail page
                            },
                            child: const Text("Yes, Cancel"),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text(
                    "Cancel Order",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // ================= ITEMS =================
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Items",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...order.items.map(
                    (i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              i.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text("₹${i.price}"),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ================= DELIVERY INFO =================
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Delivery Information",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text("Address: ${order.address}"),
                  Text("Mobile: ${order.mobile}"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= CARD =================
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: child,
    );
  }
}
