```
==============================================================
 DAY __  |  24/12/2026  |  DESIGN PRINCIPLES  (Dive Into Design Patterns)
==============================================================
```

## IN MY OWN WORDS

Three basic principles sit under almost every design pattern:

1. **Encapsulate what varies**: find the parts that change and separate them from the parts that stay the same.
2. **Program to an interface, not an implementation**: depend on abstractions, not concrete classes.
3. **Favor composition over inheritance**: build behavior by combining objects ("has-a") rather than by extending classes ("is-a").

_(One-liners above are from the book. After re-reading, write 2-3 lines per principle in your own words here.)_

## 1. ENCAPSULATE WHAT VARIES

**Idea**: identify what changes often and move it into its own method or class. A change then touches one place instead of rippling through the code. Think of ship compartments: a leak floods one section, not the whole hull.

```dart
// BAD: tax rules are tangled into order logic, so every tax change edits Order
class Order {
  final List<double> prices;
  final String country;
  Order(this.prices, this.country);

  double getOrderTotal() {
    final subtotal = prices.fold(0.0, (a, b) => a + b);
    if (country == 'US') return subtotal * 1.07;
    if (country == 'IN') return subtotal * 1.18;
    return subtotal;
  }
}
```

```dart
// GOOD: what varies (tax) lives in its own class
class TaxCalculator {
  double rate(String country) =>
      switch (country) { 'US' => 0.07, 'IN' => 0.18, _ => 0.0 };
}

class Order {
  final List<double> prices;
  final String country;
  final TaxCalculator _tax;
  Order(this.prices, this.country, this._tax);

  double getOrderTotal() {
    final subtotal = prices.fold(0.0, (a, b) => a + b);
    return subtotal * (1 + _tax.rate(country));
  }
}
```

Works at two levels: first pull it into a **method**, then, as it grows, into its own **class**.

## 2. PROGRAM TO AN INTERFACE, NOT AN IMPLEMENTATION

**Idea**: a class should depend on what another object _can do_ (an abstraction), not on _which concrete class_ it is. You know the design is flexible when you can add new types without touching existing code.

```dart
// BAD: Checkout is welded to Stripe
class StripePayment {
  void charge(double amount) => print('Stripe: $amount');
}

class Checkout {
  final StripePayment payment = StripePayment();
  void pay(double amount) => payment.charge(amount);
}
```

```dart
// GOOD: Checkout only knows the PaymentGateway contract
abstract interface class PaymentGateway {
  void charge(double amount);
}

class StripePayment implements PaymentGateway {
  @override
  void charge(double amount) => print('Stripe: $amount');
}

class RazorpayPayment implements PaymentGateway {
  @override
  void charge(double amount) => print('Razorpay: $amount');
}

class Checkout {
  final PaymentGateway payment;
  Checkout(this.payment);
  void pay(double amount) => payment.charge(amount);
}
// Checkout(RazorpayPayment()).pay(499); no change to Checkout
```

**Steps to apply it**: (1) find what one class needs from the other, (2) describe those methods in an interface, (3) make the dependency implement it, (4) make the user depend on the interface.

## 3. FAVOR COMPOSITION OVER INHERITANCE

**Problems with inheritance** (from the book):

- a subclass can't shrink its parent's interface (the Penguin `fly()` problem)
- it must implement all abstract methods, even useless ones
- overriding must stay compatible with the parent's behavior
- subclasses are tightly coupled to the parent: a parent change can break them
- reusing code across several traits creates **class explosion**

```
Transport
 ├─ Car   ─ ElectricCar  ─ AutopilotElectricCar ...
 └─ Truck ─ ElectricTruck ─ AutopilotElectricTruck ...
2 vehicles x 2 engines x 2 drivers = 8 classes; a third engine makes 12
```

**Composition fix**: `Transport` _has an_ `Engine` and _has a_ `Driver`, and delegates work to them.

```dart
abstract interface class Engine { void start(); }
class ElectricEngine implements Engine {
  @override
  void start() => print('silent start');
}
class CombustionEngine implements Engine {
  @override
  void start() => print('vroom');
}

abstract interface class Driver { void navigate(); }
class HumanDriver implements Driver {
  @override
  void navigate() => print('human steering');
}
class Autopilot implements Driver {
  @override
  void navigate() => print('autopilot steering');
}

class Transport {
  final Engine engine;
  final Driver driver;
  Transport(this.engine, this.driver);

  void deliver() {
    engine.start();
    driver.navigate();
  }
}

// 2 engines + 2 drivers = 4 small classes, any combination:
// Transport(ElectricEngine(), Autopilot()).deliver();
```

## CORRECTIONS / THINGS TO WATCH

1. **Principle 1 vs the encapsulation pillar**: the pillar is about _hiding_ details behind an interface. The principle is a _habit of finding_ the parts likely to change and isolating them. Tip: the code you keep editing is usually what varies.
2. **"Interface" in principle 2 is broad.** It means any abstraction: an interface, an abstract class, or just the public methods. It is not only the `interface` keyword.
3. **Don't over-abstract.** An interface for something that will never change adds noise. Use it where a swap is realistic (payments, storage, network).
4. **Composition over inheritance does not mean never inherit.** Use inheritance for a real, stable "is-a". Use composition when combinations multiply or behavior must change later.
5. **The three principles work together**: in the Transport fix, Engine and Driver were the _varying parts_ (1), made into _interfaces_ (2), and _combined_ instead of inherited (3).
6. **Composition here includes aggregation.** The book uses the word loosely for any "has-a" (see the Relations note). Swapping parts at runtime needs non-final fields, and that idea becomes the **Strategy** pattern later.

## WHY

- Changes stay small and contained, so code is cheaper to maintain.
- New behavior arrives by adding classes, not editing working ones.
- Most patterns are these principles applied: Strategy (3), Factory Method (2), Observer (1 and 2).

## EXERCISES

1. In one of your Flutter screens, find something that changes often (an API, a format, a rule). How would you isolate it?
2. Which of your classes depend directly on a concrete class like `FirebaseAuth` or `Dio`? Write the interface that would replace it.
3. Model `Bird`, `Penguin` and `Eagle` using composition instead of inheritance.
4. Add a `HybridEngine` to the Transport example. How many existing classes change?

## REAL LIFE USES

- **Principle 1**: keeping API URLs, themes and validation rules in separate classes or config.
- **Principle 2**: a repository interface with remote and local implementations, which makes mocking in tests easy.
- **Principle 3**: Flutter itself prefers composition: you build UI by nesting small widgets instead of extending big ones.
