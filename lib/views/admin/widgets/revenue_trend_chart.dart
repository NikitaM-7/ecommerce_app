import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/orders_controller.dart';

class RevenueTrendChart extends StatelessWidget {
  RevenueTrendChart({super.key});

  final OrdersController orders = Get.find<OrdersController>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      final List<double> data = orders.adminRevenueTrend;

      // ---------- NOT ENOUGH DATA ----------
      if (data.length < 2) {
        return Container(
          height: 180,
          alignment: Alignment.center,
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
          child: Text(
            "Not enough data for trend",
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        );
      }

      final double maxValue = data.reduce((a, b) => a > b ? a : b);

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
              "Revenue Trend",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 160,
              width: double.infinity,
              child: AnimatedRevenueLineChart(
                data: data,
                maxValue: maxValue,
                scheme: cs,
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ===================================================
// ================= ANIMATED CHART ==================
// ===================================================

class AnimatedRevenueLineChart extends StatefulWidget {
  final List<double> data;
  final double maxValue;
  final ColorScheme scheme;

  const AnimatedRevenueLineChart({
    super.key,
    required this.data,
    required this.maxValue,
    required this.scheme,
  });

  @override
  State<AnimatedRevenueLineChart> createState() =>
      _AnimatedRevenueLineChartState();
}

class _AnimatedRevenueLineChartState extends State<AnimatedRevenueLineChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        return CustomPaint(
          painter: _AnimatedLineChartPainter(
            data: widget.data,
            maxValue: widget.maxValue,
            scheme: widget.scheme,
            factor: _animation.value,
          ),
        );
      },
    );
  }
}

class _AnimatedLineChartPainter extends CustomPainter {
  final List<double> data;
  final double maxValue;
  final ColorScheme scheme;
  final double factor;

  _AnimatedLineChartPainter({
    required this.data,
    required this.maxValue,
    required this.scheme,
    required this.factor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = scheme.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintDot = Paint()
      ..color = scheme.primary
      ..style = PaintingStyle.fill;

    final path = Path();

    for (int i = 0; i < data.length; i++) {
      final double x = (i / (data.length - 1)) * size.width;
      final double y = size.height - (data[i] / maxValue) * size.height * factor;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }

      canvas.drawCircle(Offset(x, y), 4, paintDot);
    }

    canvas.drawPath(path, paintLine);

    // -------- Tooltip-like effect on tap --------
    // (Optional: Add gesture detector in parent widget if needed)
  }

  @override
  bool shouldRepaint(covariant _AnimatedLineChartPainter oldDelegate) =>
      oldDelegate.factor != factor || oldDelegate.data != data;
}
