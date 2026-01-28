import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/orders_controller.dart';

class AdminAnalyticsChart extends StatelessWidget {
  AdminAnalyticsChart({super.key});

  final OrdersController orders = Get.find<OrdersController>();

  static const List<String> statuses = [
    "Placed",
    "Packed",
    "Shipped",
    "Delivered",
    "Cancelled",
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      final counts = orders.adminStatusCount;

      if (counts.values.every((v) => v == 0)) {
        return _emptyState(theme);
      }

      final maxValue =
          counts.values.fold<int>(1, (a, b) => a > b ? a : b);

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: isDark
              ? const LinearGradient(
                  colors: [Color(0xFF020617), Color(0xFF0F172A)],
                )
              : const LinearGradient(
                  colors: [Colors.white, Color(0xFFF8FAFC)],
                ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              blurRadius: 20,
              offset: const Offset(0, 10),
              color: Colors.black.withOpacity(isDark ? 0.5 : 0.08),
            ),
          ],
          border: Border.all(color: cs.outline.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= HEADER =================
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: cs.primary.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.analytics, color: cs.primary),
                ),
                const SizedBox(width: 10),
                Text(
                  "Order Analytics",
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),

            const SizedBox(height: 26),

            // ================= BAR + LINE =================
            SizedBox(
              height: 180,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  // ---------- LINE CHART ----------
                  CustomPaint(
                    size: const Size(double.infinity, 160),
                    painter: _LineChartPainter(
                      statuses
                          .map((s) => (counts[s] ?? 0) / maxValue)
                          .toList(),
                      cs.primary,
                    ),
                  ),

                  // ---------- BARS ----------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: statuses.map((status) {
                      final count = counts[status] ?? 0;
                      final heightFactor = count / maxValue;

                      return _AnimatedBar(
                        status: status,
                        count: count,
                        heightFactor: heightFactor,
                        color: _colorForStatus(status, cs),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // ================= EMPTY =================
  Widget _emptyState(ThemeData theme) {
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(Icons.analytics, size: 44, color: cs.primary),
          const SizedBox(height: 10),
          Text("No analytics yet",
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Color _colorForStatus(String status, ColorScheme cs) {
    switch (status) {
      case "Placed":
        return cs.primary;
      case "Packed":
        return Colors.orange;
      case "Shipped":
        return cs.secondary;
      case "Delivered":
        return Colors.green;
      case "Cancelled":
        return cs.error;
      default:
        return cs.outline;
    }
  }
}

/* ===========================================================
   ===================== BAR WIDGET ==========================
   =========================================================== */

class _AnimatedBar extends StatelessWidget {
  final String status;
  final int count;
  final double heightFactor;
  final Color color;

  const _AnimatedBar({
    required this.status,
    required this.count,
    required this.heightFactor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: "$status : $count orders",
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: heightFactor),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutBack,
        builder: (_, value, __) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(count.toString(),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Container(
                width: 28,
                height: 130 * value,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [color, color.withOpacity(0.6)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 56,
                child: Text(
                  status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/* ===========================================================
   ===================== LINE PAINTER =========================
   =========================================================== */

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final Color color;

  _LineChartPainter(this.values, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.7)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();

    for (int i = 0; i < values.length; i++) {
      final x = (size.width / (values.length - 1)) * i;
      final y = size.height - (size.height * values[i]);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => true;
}
