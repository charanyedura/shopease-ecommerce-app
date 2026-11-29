import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/order.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/cart_badge_button.dart';
import '../../../core/widgets/order_status_badge.dart';
import '../../../core/widgets/product_image.dart';
import '../../../core/widgets/responsive_center.dart';
import '../store_view_model.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({
    super.key,
    required this.viewModel,
    required this.onOpenCart,
    required this.onBrowseShop,
  });

  final StoreViewModel viewModel;
  final VoidCallback onOpenCart;
  final VoidCallback onBrowseShop;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final orders = viewModel.orders;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'My Orders',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              CartBadgeButton(
                itemCount: viewModel.cartItemCount,
                onPressed: onOpenCart,
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: orders.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 72,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No orders placed yet',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Your completed orders will appear here.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: onBrowseShop,
                          child: const Text('Start Shopping'),
                        ),
                      ],
                    ),
                  ),
                )
              : ResponsiveCenter(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return _OrderCard(
                        order: order,
                        onTap: () => _showOrderDetails(context, order),
                      );
                    },
                  ),
                ),
        );
      },
    );
  }

  void _showOrderDetails(BuildContext context, Order initialOrder) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            final order = viewModel.orders.firstWhere(
              (o) => o.id == initialOrder.id,
              orElse: () => initialOrder,
            );
            final theme = Theme.of(context);
            final nextStatus = order.status.next;
            final paymentLabel = order.upiId != null && order.upiId!.isNotEmpty
                ? '${order.paymentMethod.label} (${order.upiId})'
                : order.paymentMethod.label;

            return DraggableScrollableSheet(
              initialChildSize: 0.72,
              minChildSize: 0.45,
              maxChildSize: 0.92,
              expand: false,
              builder: (_, scrollController) {
                return ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order Details',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                order.id,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OrderStatusBadge(status: order.status),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _StatusTimeline(status: order.status),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          _DetailRow(
                            label: 'Date',
                            value: formatOrderDate(order.createdAt),
                          ),
                          const SizedBox(height: 6),
                          _DetailRow(
                            label: 'Payment',
                            value: paymentLabel,
                          ),
                          const SizedBox(height: 6),
                          _DetailRow(
                            label: 'Total Amount',
                            value: formatPrice(order.totalAmount),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Products Ordered (${order.totalQuantity})',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final item in order.items) ...[
                      Row(
                        children: [
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: ProductImage(
                              assetPath: item.imageAsset,
                              borderRadius: 8,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productName,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${item.quantity} × ${formatPrice(item.unitPrice)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatPrice(item.subtotal),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 18),
                    ],
                    if (nextStatus != null) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        key: Key('advance_status_${order.id}'),
                        onPressed: () =>
                            viewModel.advanceOrderStatus(order.id),
                        icon: const Icon(Icons.update),
                        label: Text('Mark as ${nextStatus.label}'),
                      ),
                    ],
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onTap,
  });

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final productsSummary = order.items
        .map((item) => '${item.productName} × ${item.quantity}')
        .join(', ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      order.id,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  OrderStatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                formatOrderDate(order.createdAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                productsSummary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.paymentMethod.label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        formatPrice(order.totalAmount),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.chevron_right),
                    label: const Text('View Details'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final currentIndex = OrderStatus.values.indexOf(status);
    final theme = Theme.of(context);

    return Row(
      children: [
        for (var i = 0; i < OrderStatus.values.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                Icon(
                  i <= currentIndex
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: i <= currentIndex
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                  size: 22,
                ),
                const SizedBox(height: 4),
                Text(
                  OrderStatus.values[i].label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight:
                        i <= currentIndex ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          if (i < OrderStatus.values.length - 1)
            Expanded(
              child: Divider(
                thickness: 2,
                color: i < currentIndex
                    ? theme.colorScheme.primary
                    : Colors.grey.shade300,
              ),
            ),
        ],
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
