import 'package:material_ui/material_ui.dart';

import '../../../domain/models/order.dart';

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({
    super.key,
    required this.status,
  });

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor, icon) = switch (status) {
      OrderStatus.placed => (
          const Color(0xFFE0E7FF),
          const Color(0xFF3730A3),
          Icons.receipt_long_outlined,
        ),
      OrderStatus.processing => (
          const Color(0xFFFEF3C7),
          const Color(0xFF92400E),
          Icons.local_shipping_outlined,
        ),
      OrderStatus.delivered => (
          const Color(0xFFD1FAE5),
          const Color(0xFF065F46),
          Icons.check_circle_outline,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fgColor),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              color: fgColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
