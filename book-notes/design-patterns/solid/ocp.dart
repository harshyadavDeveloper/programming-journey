// SOLID 2/5: Open/Closed Principle (OCP)
// Classes should be OPEN for extension but CLOSED for modification.
// Run: dart run ocp.dart

// ---------------------------------------------------------------
// BAD: every new shipping type means editing this (already tested) class
// ---------------------------------------------------------------
class BadOrder {
  final double subtotal;
  final String shippingType;
  BadOrder(this.subtotal, this.shippingType);

  double shippingCost() {
    if (shippingType == 'ground') return 5;
    if (shippingType == 'air') return 20;
    // Adding 'drone' means opening THIS class again and risking old behavior.
    return 0;
  }

  double total() => subtotal + shippingCost();
}

// ---------------------------------------------------------------
// GOOD: Order is closed; new shipping types extend it from outside
// ---------------------------------------------------------------
abstract interface class ShippingMethod {
  double cost();
}

class Ground implements ShippingMethod {
  @override
  double cost() => 5;
}

class Air implements ShippingMethod {
  @override
  double cost() => 20;
}

// NEW requirement: written later, and Order does not change at all.
class Drone implements ShippingMethod {
  @override
  double cost() => 12;
}

class Order {
  final double subtotal;
  final ShippingMethod shipping;
  Order(this.subtotal, this.shipping);

  double total() => subtotal + shipping.cost();
}

void main() {
  print('--- BAD ---');
  print(BadOrder(100, 'air').total()); // 120.0
  print(BadOrder(100, 'drone').total()); // 100.0 (silently wrong: not handled)

  print('\n--- GOOD ---');
  print(Order(100, Air()).total()); // 120.0
  print(Order(100, Drone()).total()); // 112.0, no edit to Order
}
