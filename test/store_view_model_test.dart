import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_ease/data/dummy_products.dart';
import 'package:shop_ease/data/services/local_storage_service.dart';
import 'package:shop_ease/domain/models/order.dart';
import 'package:shop_ease/ui/features/store/store_view_model.dart';

void main() {
  group('StoreViewModel & Persistence', () {
    late LocalStorageService storageService;
    late StoreViewModel viewModel;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storageService = LocalStorageService();
      viewModel = StoreViewModel(storageService: storageService);
      await viewModel.init();
    });

    test('adds items, adjusts quantities, and computes totals accurately',
        () async {
      final first = dummyProducts[0]; // 2499
      final second = dummyProducts[6]; // 599

      await viewModel.addToCart(first);
      await viewModel.addToCart(first);
      await viewModel.addToCart(second);

      expect(viewModel.cartItemCount, 3);
      expect(viewModel.cartTotal, 2499 * 2 + 599);

      await viewModel.decrementQuantity(first.id);
      expect(viewModel.quantityForProduct(first.id), 1);
      expect(viewModel.cartItemCount, 2);

      await viewModel.decrementQuantity(second.id);
      expect(viewModel.quantityForProduct(second.id), 0);
      expect(viewModel.cartItems.length, 1);

      await viewModel.incrementQuantity(first.id);
      expect(viewModel.cartTotal, 2499 * 2);

      await viewModel.removeFromCart(first.id);
      expect(viewModel.cartItems, isEmpty);
      expect(viewModel.cartTotal, 0);
    });

    test('places order, clears cart, persists locally, and advances status',
        () async {
      final product = dummyProducts[1]; // 3299
      await viewModel.addToCart(product);

      final order = await viewModel.placeOrder(
        paymentMethod: PaymentMethod.upi,
        upiId: 'tester@okaxis',
      );

      expect(order.id, startsWith('ORD-'));
      expect(order.paymentMethod, PaymentMethod.upi);
      expect(order.upiId, 'tester@okaxis');
      expect(order.status, OrderStatus.placed);
      expect(order.totalAmount, 3299);
      expect(viewModel.cartItems, isEmpty);
      expect(viewModel.orders.length, 1);

      await viewModel.advanceOrderStatus(order.id);
      expect(viewModel.orders.first.status, OrderStatus.processing);

      await viewModel.advanceOrderStatus(order.id);
      expect(viewModel.orders.first.status, OrderStatus.delivered);

      // Re-create ViewModel to verify SharedPreferences persistence
      final restoredViewModel =
          StoreViewModel(storageService: LocalStorageService());
      await restoredViewModel.init();

      expect(restoredViewModel.cartItems, isEmpty);
      expect(restoredViewModel.orders.length, 1);
      expect(restoredViewModel.orders.first.id, order.id);
      expect(restoredViewModel.orders.first.status, OrderStatus.delivered);
      expect(restoredViewModel.orders.first.upiId, 'tester@okaxis');
    });

    test('persists cart across restarts before checkout', () async {
      await viewModel.addToCart(dummyProducts[0]);
      await viewModel.addToCart(dummyProducts[2]);

      final restoredViewModel =
          StoreViewModel(storageService: LocalStorageService());
      await restoredViewModel.init();

      expect(restoredViewModel.cartItemCount, 2);
      expect(
        restoredViewModel.cartTotal,
        dummyProducts[0].price + dummyProducts[2].price,
      );
    });
  });
}
