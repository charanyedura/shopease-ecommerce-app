import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/order.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/product_image.dart';
import '../../../core/widgets/responsive_center.dart';
import '../store_view_model.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.viewModel,
    required this.onViewOrders,
  });

  final StoreViewModel viewModel;
  final VoidCallback onViewOrders;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentMethod _selectedMethod = PaymentMethod.cashOnDelivery;
  final TextEditingController _upiController = TextEditingController();
  bool _isSubmitting = false;
  String? _upiError;

  static const List<String> _quickUpiApps = [
    'GPay',
    'PhonePe',
    'Paytm',
  ];

  @override
  void dispose() {
    _upiController.dispose();
    super.dispose();
  }

  Future<void> _confirmOrder() async {
    if (_selectedMethod == PaymentMethod.upi) {
      final upi = _upiController.text.trim();
      if (upi.isEmpty || !upi.contains('@')) {
        setState(() {
          _upiError = 'Enter a valid UPI ID (for example: name@okaxis)';
        });
        return;
      }
    }

    setState(() {
      _upiError = null;
      _isSubmitting = true;
    });

    if (_selectedMethod == PaymentMethod.upi) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }

    final order = await widget.viewModel.placeOrder(
      paymentMethod: _selectedMethod,
      upiId: _selectedMethod == PaymentMethod.upi
          ? _upiController.text.trim()
          : null,
    );

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => OrderSuccessScreen(
          order: order,
          onViewOrders: widget.onViewOrders,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = widget.viewModel.cartItems;
    final total = widget.viewModel.cartTotal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout & Payment'),
      ),
      body: ResponsiveCenter(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text(
              'Order Summary',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      Row(
                        children: [
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: ProductImage(
                              assetPath: items[i].product.imageAsset,
                              borderRadius: 8,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  items[i].product.name,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Qty: ${items[i].quantity} × ${formatPrice(items[i].product.price)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatPrice(items[i].subtotal),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (i < items.length - 1) const Divider(height: 20),
                    ],
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Delivery Fee'),
                        Text(
                          'FREE',
                          style: TextStyle(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Payable',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          formatPrice(total),
                          key: const Key('checkout_total_payable'),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Select Payment Method',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: RadioGroup<PaymentMethod>(
                groupValue: _selectedMethod,
                onChanged: (value) {
                  if (value == null || _isSubmitting) return;
                  setState(() {
                    _selectedMethod = value;
                    _upiError = null;
                  });
                },
                child: Column(
                  children: [
                    RadioListTile<PaymentMethod>(
                      key: const Key('payment_cod'),
                      value: PaymentMethod.cashOnDelivery,
                      title: const Text(
                        'Cash on Delivery',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Pay with cash or QR when your order arrives',
                      ),
                      secondary: const Icon(Icons.payments_outlined),
                    ),
                    const Divider(height: 1),
                    RadioListTile<PaymentMethod>(
                      key: const Key('payment_upi'),
                      value: PaymentMethod.upi,
                      title: const Text(
                        'UPI Payment (Simulated)',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Instant simulated verification via UPI ID',
                      ),
                      secondary:
                          const Icon(Icons.account_balance_wallet_outlined),
                    ),
                    if (_selectedMethod == PaymentMethod.upi)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              children: _quickUpiApps.map((app) {
                                return ActionChip(
                                  label: Text(app),
                                  onPressed: () {
                                    _upiController.text =
                                        'user@${app.toLowerCase()}';
                                    setState(() => _upiError = null);
                                  },
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              key: const Key('upi_id_input'),
                              controller: _upiController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: 'UPI ID',
                                hintText: 'e.g. demo@okaxis',
                                errorText: _upiError,
                                prefixIcon: const Icon(Icons.alternate_email),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(color: Colors.grey.shade200),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('confirm_order_button'),
              onPressed: _isSubmitting || items.isEmpty ? null : _confirmOrder,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: Text(
                _isSubmitting
                    ? 'Processing Payment...'
                    : 'Confirm Order (${formatPrice(total)})',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
