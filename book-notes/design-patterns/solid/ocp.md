```
==============================================================
 DAY __  |  24/12/2026  |  SOLID 2/5: OPEN/CLOSED PRINCIPLE (OCP)
==============================================================
```

## IN MY OWN WORDS

**Classes should be open for extension but closed for modification.**
- **Open**: you can extend it, add new behavior.
- **Closed**: it is ready for others to use. Its interface is clearly defined and will not change, so I don't edit its code.

_(The rule above is from the book. After re-reading, write it in your own words here.)_

## EXAMPLE

`Order` calculates shipping with `if (type == 'ground') ... else if (type == 'air')`. Adding a drone option means reopening a class that is already tested. Instead, put each shipping type in its own class behind an interface, and `Order` never changes again.

```mermaid
classDiagram
    class ShippingMethod {
        <<interface>>
        +cost() double
    }
    Order --> ShippingMethod
    Ground ..|> ShippingMethod
    Air ..|> ShippingMethod
    Drone ..|> ShippingMethod
```

## CODE

Full bad + good versions are in `ocp.dart` (run with `dart run ocp.dart`). The core of the fix:

```dart
abstract interface class ShippingMethod { double cost(); }
class Order { final ShippingMethod shipping; double total() => subtotal + shipping.cost(); }
class Drone implements ShippingMethod { /* new type, Order untouched */ }
```

## THINGS TO WATCH

1. **Bug fixes are allowed.** "Closed" doesn't mean frozen. If `Order` has a bug, fix it. The principle is about adding *new behavior* without rewriting working code.
2. **The usual tool is polymorphism**: an interface plus one class per variation (this is the Strategy pattern, coming later in the book).
3. **A long `if/else` or `switch` on a type or string is the smell** that points to OCP.
4. **Don't predict every future change.** Add the abstraction when a variation actually appears or is clearly coming, not for everything.
5. **Subclassing is another way to extend** a finished class without editing it, but composition (as above) is usually the safer choice, as in the last note.

## WHY

- Tested code stays untouched, so new features can't break old ones.
- New behavior arrives as new classes, which are easy to add and remove.
- It reduces the risk in shared or framework-style code.

## EXERCISES

1. Add an `Express` shipping type to `ocp.dart`. How many existing classes change?
2. Rewrite `String discountFor(String userType)` that uses `if (userType == 'student') ... else if ('senior') ...` so it follows OCP.
3. Find a `switch` on a type in your own code. What would the interface be?

## REAL LIFE USES

- **Flutter**: you add a new screen or widget without editing the framework, because `Widget` is open for extension.
- **Payments / auth providers**: add a new provider class instead of editing a big switch.
- **Validators**: a list of `Validator` objects, where a new rule is a new class.