import '../domain/models/product.dart';

const List<Product> dummyProducts = [
  Product(
    id: 'prod_headphones',
    name: 'Wireless ANC Headphones',
    category: 'Audio',
    price: 2499,
    description:
        'Over-ear Bluetooth 5.3 headphones with active noise cancellation and 35-hour battery life.',
    imageAsset: 'assets/images/headphones.png',
    rating: 4.8,
  ),
  Product(
    id: 'prod_smartwatch',
    name: 'Smart Fitness Watch',
    category: 'Wearables',
    price: 3299,
    description:
        'AMOLED health tracker with heart-rate monitor, SpO2 sensor, and 7-day battery backup.',
    imageAsset: 'assets/images/smartwatch.png',
    rating: 4.6,
  ),
  Product(
    id: 'prod_sneakers',
    name: 'AeroRun Sneakers',
    category: 'Footwear',
    price: 2199,
    description:
        'Breathable knit running shoes with cushioned EVA midsole for daily training.',
    imageAsset: 'assets/images/sneakers.png',
    rating: 4.5,
  ),
  Product(
    id: 'prod_backpack',
    name: 'Urban Laptop Backpack',
    category: 'Accessories',
    price: 1599,
    description:
        'Water-resistant 24L backpack with padded 16-inch laptop compartment and quick-access pocket.',
    imageAsset: 'assets/images/backpack.png',
    rating: 4.7,
  ),
  Product(
    id: 'prod_speaker',
    name: 'Mini Bass Speaker',
    category: 'Audio',
    price: 1299,
    description:
        'Compact IPX6 splash-proof Bluetooth speaker delivering rich 360-degree stereo sound.',
    imageAsset: 'assets/images/speaker.png',
    rating: 4.4,
  ),
  Product(
    id: 'prod_sunglasses',
    name: 'Polarized Aviator Shades',
    category: 'Accessories',
    price: 899,
    description:
        'UV400 polarized lenses mounted in a lightweight matte alloy frame.',
    imageAsset: 'assets/images/sunglasses.png',
    rating: 4.3,
  ),
  Product(
    id: 'prod_mug',
    name: 'Insulated Travel Mug',
    category: 'Home',
    price: 599,
    description:
        'Double-wall stainless steel 450ml mug that keeps beverages hot for up to 6 hours.',
    imageAsset: 'assets/images/mug.png',
    rating: 4.6,
  ),
  Product(
    id: 'prod_keyboard',
    name: 'Compact Mechanical Keyboard',
    category: 'Electronics',
    price: 3799,
    description:
        '75% wireless tactile mechanical keyboard with hot-swappable switches and USB-C charging.',
    imageAsset: 'assets/images/keyboard.png',
    rating: 4.9,
  ),
];
