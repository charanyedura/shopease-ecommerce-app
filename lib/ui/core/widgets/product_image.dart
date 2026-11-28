import 'package:material_ui/material_ui.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.assetPath,
    this.borderRadius = 12,
    this.fit = BoxFit.cover,
  });

  final String assetPath;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        assetPath,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: Icon(
              Icons.shopping_bag_outlined,
              size: 36,
              color: Theme.of(context).colorScheme.primary,
            ),
          );
        },
      ),
    );
  }
}
