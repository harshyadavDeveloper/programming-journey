// SOLID 1/5: Single Responsibility Principle (SRP)
// A class should have only ONE reason to change.
// Run: dart run srp.dart

class Item {
  final String name;
  final double price;
  const Item(this.name, this.price);
}

// ---------------------------------------------------------------
// BAD: one class with THREE reasons to change
//   - pricing rules change      -> edit this class
//   - receipt layout changes    -> edit this class
//   - database schema changes   -> edit this class
// ---------------------------------------------------------------
class BadShoppingCart {
  final List<Item> items = [];

  void add(Item item) => items.add(item);

  // job 1: business logic
  double total() => items.fold(0.0, (sum, i) => sum + i.price);

  // job 2: presentation
  void printReceipt() {
    for (final i in items) {
      print('${i.name}: \$${i.price}');
    }
    print('Total: \$${total()}');
  }

  // job 3: storage
  void saveToDatabase() =>
      print('INSERT INTO carts ... (${items.length} items)');
}

// ---------------------------------------------------------------
// GOOD: each class has exactly one reason to change
// ---------------------------------------------------------------
class Cart {
  // only holds items and totals them
  final List<Item> items = [];

  void add(Item item) => items.add(item);

  double get total => items.fold(0.0, (sum, i) => sum + i.price);
}

class ReceiptPrinter {
  // only presentation: change the layout here and nowhere else
  void printReceipt(Cart cart) {
    for (final i in cart.items) {
      print('${i.name}: \$${i.price}');
    }
    print('Total: \$${cart.total}');
  }
}

class CartRepository {
  // only storage: change the database here and nowhere else
  void save(Cart cart) =>
      print('INSERT INTO carts ... (${cart.items.length} items)');
}

void main() {
  print('--- BAD: one class does everything ---');
  final bad = BadShoppingCart()
    ..add(const Item('Book', 12.5))
    ..add(const Item('Pen', 2.5));
  bad.printReceipt();
  bad.saveToDatabase();

  print('\n--- GOOD: one class per responsibility ---');
  final cart = Cart()
    ..add(const Item('Book', 12.5))
    ..add(const Item('Pen', 2.5));
  ReceiptPrinter().printReceipt(cart);
  CartRepository().save(cart);

  // Receipt layout changes?   -> edit only ReceiptPrinter
  // Switch to Firestore?      -> edit only CartRepository
  // New discount rule?        -> edit only Cart
}
