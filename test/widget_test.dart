import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_ease/data/dummy_products.dart';
import 'package:shop_ease/data/services/local_storage_service.dart';
import 'package:shop_ease/main.dart';
import 'package:shop_ease/ui/features/store/store_view_model.dart';

void main() {
  group('ShopEase App End-to-End Flow', () {
    late StoreViewModel viewModel;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      viewModel = StoreViewModel(storageService: LocalStorageService());
      await viewModel.init();
    });

    testWidgets(
        'completes full shopping journey from Home to Cart, Checkout (COD), Order Success, and My Orders',
        (WidgetTester tester) async {
      await tester.pumpWidget(ShopEaseApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      // Screen 1: Home / Product Listing
      final firstProduct = dummyProducts.first;
      expect(find.text('ShopEase'), findsOneWidget);
      expect(find.text(firstProduct.name), findsOneWidget);

      await tester.tap(find.byKey(Key('add_to_cart_${firstProduct.id}')));
      await tester.pumpAndSettle();
      expect(viewModel.cartItemCount, 1);

      // Navigate to Screen 2: Shopping Cart
      await tester.tap(find.byKey(const Key('appbar_cart_button')));
      await tester.pumpAndSettle();

      expect(find.text('Shopping Cart (1)'), findsOneWidget);
      expect(find.byKey(const Key('cart_total_amount')), findsOneWidget);

      // Increase quantity to 2
      await tester.tap(find.byKey(Key('inc_${firstProduct.id}')));
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Shopping Cart (2)'), findsOneWidget);

      // Navigate to Screen 3: Checkout / Payment
      await tester.tap(find.byKey(const Key('proceed_to_checkout_button')));
      await tester.pumpAndSettle();

      expect(find.text('Checkout & Payment'), findsOneWidget);
      expect(find.text('Cash on Delivery'), findsOneWidget);
      expect(find.text('UPI Payment (Simulated)'), findsOneWidget);

      // Confirm Order with Cash on Delivery
      await tester.tap(find.byKey(const Key('confirm_order_button')));
      await tester.pumpAndSettle();

      // Screen 4: Order Success
      expect(find.text('Order Placed Successfully!'), findsOneWidget);
      expect(find.byKey(const Key('success_order_id')), findsOneWidget);
      expect(find.text('Cash on Delivery'), findsOneWidget);

      final createdOrderId = viewModel.orders.first.id;
      expect(find.text(createdOrderId), findsOneWidget);

      // Navigate to Screen 5: My Orders
      await tester.tap(find.byKey(const Key('view_orders_button')));
      await tester.pumpAndSettle();

      expect(find.text('My Orders'), findsWidgets);
      expect(find.text(createdOrderId), findsOneWidget);
      expect(find.text('Placed'), findsOneWidget);

      // Open Order Details sheet and advance status to Processing
      await tester.tap(find.text(createdOrderId));
      await tester.pumpAndSettle();

      expect(find.text('Order Details'), findsOneWidget);
      final advanceBtn = find.byKey(Key('advance_status_$createdOrderId'));
      await tester.ensureVisible(advanceBtn);
      await tester.tap(advanceBtn);
      await tester.pumpAndSettle();
      expect(find.text('Processing'), findsWidgets);
    });

    testWidgets('validates and completes simulated UPI checkout',
        (WidgetTester tester) async {
      await tester.pumpWidget(ShopEaseApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      final product = dummyProducts[6];
      await viewModel.addToCart(product);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('appbar_cart_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('proceed_to_checkout_button')));
      await tester.pumpAndSettle();

      // Select UPI Payment
      await tester.tap(find.byKey(const Key('payment_upi')));
      await tester.pumpAndSettle();

      // Try submitting without UPI ID -> validation error
      await tester.tap(find.byKey(const Key('confirm_order_button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a valid UPI ID (for example: name@okaxis)'),
        findsOneWidget,
      );

      // Enter valid UPI ID and confirm
      await tester.enterText(
        find.byKey(const Key('upi_id_input')),
        'alex@okicici',
      );
      await tester.tap(find.byKey(const Key('confirm_order_button')));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      expect(find.text('Order Placed Successfully!'), findsOneWidget);
      expect(find.text('UPI Payment (alex@okicici)'), findsOneWidget);
    });
  });
}
