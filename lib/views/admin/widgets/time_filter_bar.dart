import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/orders_controller.dart';

class TimeFilterBar extends StatelessWidget {
  TimeFilterBar({super.key});

  final OrdersController orders = Get.find<OrdersController>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: TimeFilter.values.map((filter) {
            final selected = orders.selectedFilter.value == filter;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(right: 8),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                gradient: selected
                    ? LinearGradient(
                        colors: [cs.primary, cs.primaryContainer],
                      )
                    : null,
                color: selected ? null : (isDark ? Colors.grey[800] : Colors.grey[200]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: cs.primary.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: ChoiceChip(
                label: Text(
                  filter.label,
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : isDark
                            ? Colors.white70
                            : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                selected: selected,
                backgroundColor: Colors.transparent,
                selectedColor: Colors.transparent,
                onSelected: (_) {
                  orders.selectedFilter.value = filter;
                },
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
