```
==============================================================
 DAY __  |  25/12/2026  |  FACTORY METHOD  (Creational)
==============================================================
```

## IN MY OWN WORDS

At first my site supports only Stripe, so writing `StripePayment()` directly is fine. When the app scales and more payment methods arrive, `new SomePayment()` calls spread everywhere and become a hassle. So I centralize creation: `PaymentProvider payment = PaymentProvider(config)`, and the config decides whether it is Razorpay, Stripe or PayPal.

## PROBLEM IT SOLVES

Code that creates concrete classes directly (`StripeProvider()`) is tightly coupled to them. Every new type means editing every place that creates one. Factory Method moves creation behind a method so the rest of the code only talks to a common interface.

**Intent (book)**: provide a method for creating objects in a superclass, but let **subclasses decide which class to instantiate**.

## CORRECTIONS / THINGS TO TIGHTEN

1. **The problem you described is exactly right.** But "config decides which class" is a **Simple Factory** (a static factory), not the Factory Method pattern from the book. It is a very useful idiom, just not one of the 22 patterns.
2. **In real Factory Method, no switch picks the class. A subclass does**, by overriding one method (`createProvider()`).
3. **The Creator's main job is NOT creating.** It holds business logic (validate, pay, send receipt) that uses the product. The factory method is just the one step where the product comes from. Subclasses change the product without touching that workflow.
4. **Dart's `factory` keyword is a language feature, not the pattern.** A `factory` constructor may return an existing instance or a subtype, and can run logic first. It is great for building a Simple Factory.
5. **`fromJson` and Factory Method**: `User.fromJson(map)` is a static factory / factory constructor that hides how the object is built. There is no creator class and no overriding, so it is **not** the GoF pattern. If `fromJson` reads `json['type']` and returns different subclasses, it is a Simple Factory.
6. **Real Factory Method in Flutter**: `StatefulWidget.createState()`. See Real Life Uses below.

## STRUCTURE

```mermaid
classDiagram
    class PaymentProvider {
        <<interface>>
        +pay(amount)
    }
    class CheckoutService {
        <<abstract>>
        +createProvider() PaymentProvider
        +checkout(amount)
    }
    StripeProvider ..|> PaymentProvider
    RazorpayProvider ..|> PaymentProvider
    StripeCheckout --|> CheckoutService
    RazorpayCheckout --|> CheckoutService
    CheckoutService ..> PaymentProvider : uses
```

| Role                | In the example                                                         |
| ------------------- | ---------------------------------------------------------------------- |
| Product (interface) | `PaymentProvider`                                                      |
| Concrete Products   | `StripeProvider`, `RazorpayProvider`, `PayPalProvider`                 |
| Creator             | `CheckoutService` (has `createProvider()` + the `checkout()` workflow) |
| Concrete Creators   | `StripeCheckout`, `RazorpayCheckout`, `PayPalCheckout`                 |

## THREE WAYS COMPARED

|                     | Direct `new`         | Simple Factory (`fromConfig`)   | Factory Method                       |
| ------------------- | -------------------- | ------------------------------- | ------------------------------------ |
| Who picks the class | every caller         | one `switch` in one place       | a subclass, by overriding            |
| Add PayPal          | edit every call site | edit the one `switch`           | add 2 new classes, edit nothing      |
| Best when           | tiny app, one type   | you just need one place to pick | shared workflow + the product varies |

## CODE

Full runnable example (bad, Simple Factory and Factory Method) is in `factory_method.dart` (run with `dart run factory_method.dart`). The heart of the pattern:

```dart
abstract class CheckoutService {
  PaymentProvider createProvider();        // the factory method
  void checkout(double amount) {
    createProvider().pay(amount);          // workflow doesn't know the type
  }
}
class StripeCheckout extends CheckoutService {
  @override
  PaymentProvider createProvider() => StripeProvider();
}
```

## WHEN NOT TO USE

- Only one product type, and it won't change: plain `new` is fine.
- A config or JSON value already tells you the type: a Simple Factory is simpler and enough, and Factory Method would add subclasses for nothing.
- Pros (book): less coupling, creation code in one place (SRP), new products without editing old code (OCP). Con: more subclasses and more code.

## RELATED PATTERNS

- **Abstract Factory** is often built from several factory methods, and many designs start with Factory Method and evolve into Abstract Factory.
- **Template Method**: Factory Method is a specialization of it, and can be one step inside a larger Template Method.
- **Iterator**: collections use a factory method to return the right iterator.

## WHY

- Business logic depends on the `PaymentProvider` interface, not on Stripe or Razorpay.
- Adding a provider means new classes, not edits to working code.
- Each subclass has one small job: choose the product.

## EXERCISES

1. Add `UpiProvider` and `UpiCheckout` using Factory Method. Which existing classes did you change?
2. Write `factory PaymentProvider.fromJson(Map<String, dynamic> json)` that reads `json['provider']`. Which one is this, Simple Factory or Factory Method? Why?
3. Find a `createState()` in your own code. Name the Creator, the factory method and the Product.
4. For your own app, decide: Simple Factory or Factory Method for choosing a payment provider? Why?

## STILL CONFUSING

- _(fill in after re-reading)_
- Suggested to check: why does the book say the creator is "not mainly about creating"?

## REAL LIFE USES

- **Flutter `createState()`**: `StatefulWidget` is the Creator and `createState()` is the factory method. Each widget subclass overrides it to return its own `State` (the Product), while Flutter's framework code only uses the `State` interface.
- **Other Flutter factory methods**: `createElement()` on widgets and `createRenderObject()` on render widgets work the same way.
- **Dart `Iterable.iterator`**: each collection decides which `Iterator` to return.
- **Related idiom (not the pattern)**: Dart `factory` constructors such as `fromJson` are Simple Factories.
