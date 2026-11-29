# ShopEase

ShopEase is a simple shopping mobile and web app made with **Flutter** and **Dart**. Users can browse products, add items to the cart, place an order with Cash on Delivery or UPI, and check their past orders.

---

## What This App Can Do (5 Screens)

1. **Home Screen (Product List)**
   - Shows 8 dummy products with image, name, and price.
   - Has a search box, category filter buttons, and a Grid / List view switch.
   - Has an **Add to Cart** button on every product and a cart icon at the top showing how many items are in the cart.

2. **Shopping Cart Screen**
   - Shows all products you added to the cart.
   - You can increase (`+`) or decrease (`-`) the item count, or remove an item completely.
   - Shows the total order amount and a **Proceed to Checkout** button.

3. **Checkout & Payment Screen**
   - Shows the selected items and the total amount to pay.
   - Lets you pick a payment method:
     - **Cash on Delivery**
     - **UPI Payment** (simulated with a UPI ID box)
   - Has a **Confirm Order** button to place the order.

4. **Order Success Screen**
   - Shows an order confirmation message and a unique **Order ID** (like `ORD-20261128-1234`).
   - Shows the payment method, date, and ordered items.
   - Has buttons to **View My Orders** or **Continue Shopping**.

5. **My Orders Screen**
   - Shows all orders you placed earlier.
   - Each order shows the Order ID, items, total amount, payment method, and order status (**Placed**, **Processing**, or **Delivered**).
   - Tap any order to see full order details and test moving the status forward.

---

## How It Works

- **Product Data:** Stored locally as static dummy data in `lib/data/dummy_products.dart` with product images in `assets/images/`.
- **Saving Data Locally:** Uses the `shared_preferences` package (`lib/data/services/local_storage_service.dart`) so your cart and placed orders stay saved even if you close the app or refresh the browser.
- **App State:** One `StoreViewModel` (`lib/ui/features/store/store_view_model.dart`) manages products, cart math, and orders for all screens.

---

## Project Folders

```text
lib/
├── main.dart                          # App start file
├── data/
│   ├── dummy_products.dart            # 8 sample products
│   └── services/
│       └── local_storage_service.dart # Saves cart and orders locally
├── domain/
│   └── models/                        # Product, CartItem, and Order classes
└── ui/
    ├── core/                          # Theme, price formatter, shared widgets
    └── features/store/
        ├── store_view_model.dart      # App logic and state
        ├── widgets/                   # Product card and cart item card
        └── views/                     # All 5 screens + bottom navigation bar
```

---

## How to Run

### Run on Android
```bash
flutter pub get
flutter run
```

### Run on Web (Chrome)
```bash
flutter pub get
flutter run -d chrome
```

### Run Tests
```bash
flutter test
```

### Build for Release
- **Android APK:** `flutter build apk --debug`
- **Web:** `flutter build web --release` (output goes into `build/web/`)
