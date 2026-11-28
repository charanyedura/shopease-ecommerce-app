import 'package:material_ui/material_ui.dart';

import '../store_view_model.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'my_orders_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.viewModel,
  });

  final StoreViewModel viewModel;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CartScreen(
          viewModel: widget.viewModel,
          onOrderFlowComplete: () {
            if (!mounted) return;
            setState(() => _selectedIndex = 1);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final orderCount = widget.viewModel.orders.length;

        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              HomeScreen(
                viewModel: widget.viewModel,
                onOpenCart: _openCart,
              ),
              MyOrdersScreen(
                viewModel: widget.viewModel,
                onOpenCart: _openCart,
                onBrowseShop: () => setState(() => _selectedIndex = 0),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: orderCount > 0,
                  label: Text('$orderCount'),
                  child: const Icon(Icons.receipt_long_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: orderCount > 0,
                  label: Text('$orderCount'),
                  child: const Icon(Icons.receipt_long),
                ),
                label: 'My Orders',
              ),
            ],
          ),
        );
      },
    );
  }
}
