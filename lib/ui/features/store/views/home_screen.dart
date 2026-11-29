import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/product.dart';
import '../../../core/formatters.dart';
import '../../../core/widgets/cart_badge_button.dart';
import '../../../core/widgets/product_image.dart';
import '../store_view_model.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.onOpenCart,
  });

  final StoreViewModel viewModel;
  final VoidCallback onOpenCart;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isGridView = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final products = widget.viewModel.filteredProducts;
        final categories = widget.viewModel.categories;

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.storefront_rounded),
                SizedBox(width: 8),
                Text(
                  'ShopEase',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip:
                    _isGridView ? 'Switch to list view' : 'Switch to grid view',
                onPressed: () => setState(() => _isGridView = !_isGridView),
                icon: Icon(
                  _isGridView
                      ? Icons.view_list_rounded
                      : Icons.grid_view_rounded,
                ),
              ),
              CartBadgeButton(
                itemCount: widget.viewModel.cartItemCount,
                onPressed: widget.onOpenCart,
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  onChanged: widget.viewModel.setSearchQuery,
                  decoration: const InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final selected =
                        widget.viewModel.selectedCategory == category;
                    return FilterChip(
                      label: Text(category),
                      selected: selected,
                      onSelected: (_) => widget.viewModel.setCategory(category),
                    );
                  },
                ),
              ),
              Expanded(
                child: products.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 56,
                              color: theme.colorScheme.outline,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No matching products found',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      )
                    : _isGridView
                        ? _buildGrid(products)
                        : _buildList(products),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGrid(List<Product> products) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 1100
            ? 4
            : width >= 680
                ? 3
                : 2;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.66,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(
              product: product,
              quantityInCart: widget.viewModel.quantityForProduct(product.id),
              onAddToCart: () => _handleAddToCart(product),
              onTap: () => _showProductDetails(product),
            );
          },
        );
      },
    );
  }

  Widget _buildList(List<Product> products) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      itemCount: products.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          isListMode: true,
          product: product,
          quantityInCart: widget.viewModel.quantityForProduct(product.id),
          onAddToCart: () => _handleAddToCart(product),
          onTap: () => _showProductDetails(product),
        );
      },
    );
  }

  Future<void> _handleAddToCart(Product product) async {
    await widget.viewModel.addToCart(product);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          content: Text('${product.name} added to cart'),
          action: SnackBarAction(
            label: 'View Cart',
            onPressed: widget.onOpenCart,
          ),
        ),
      );
  }

  void _showProductDetails(Product product) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: SizedBox(
                  height: 180,
                  width: 180,
                  child: ProductImage(
                    assetPath: product.imageAsset,
                    borderRadius: 20,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Chip(label: Text(product.category)),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Colors.amber,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                product.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                formatPrice(product.price),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                product.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _handleAddToCart(product);
                  },
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Add to Cart'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
