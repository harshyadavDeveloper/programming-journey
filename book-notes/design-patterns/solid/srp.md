```
==============================================================
 DAY __  |  24/12/2026  |  SOLID 1/5: SINGLE RESPONSIBILITY PRINCIPLE (SRP)
==============================================================
```

## IN MY OWN WORDS

**A class should have just one reason to change.** Give each class one part of the functionality and keep that responsibility fully inside it. The main goal is to reduce complexity.

_(The rule above is from the book. After re-reading, write it in your own words here.)_

## EXAMPLE

A `ShoppingCart` that totals items, prints the receipt **and** saves to the database has three reasons to change: pricing rules, receipt layout and the database schema. A change for one risks breaking the others. The fix is one class per job.

```mermaid
classDiagram
    ReceiptPrinter ..> Cart : reads
    CartRepository ..> Cart : saves
```

## CODE

Full bad + good versions are in `srp.dart` (run with `dart run srp.dart`). The core of the fix:

```dart
class Cart              { /* items + total only */ }
class ReceiptPrinter    { void printReceipt(Cart cart) {} }   // presentation only
class CartRepository    { void save(Cart cart) {} }           // storage only
```

## THINGS TO WATCH

1. **"Reason to change" means who or what would ask for the change.** Pricing comes from the business, receipt layout from design, storage from the backend. If two different reasons force edits to one class, split it.
2. **SRP is not "one method per class" and not "tiny classes".** A class may have many methods that all serve one responsibility.
3. **Don't over-split.** Ten one-method classes for a simple feature adds complexity, the opposite of the goal. Split when different reasons to change show up.
4. **Smell**: a class name that needs "And", or a class you can only describe with "and also...".
5. **Link to the last note**: this is "encapsulate what varies" applied to whole classes.

## WHY

- A small, focused class is easier to read, test and fix.
- A change in one area doesn't ripple into unrelated code.
- Teammates can work on different responsibilities without merge conflicts.

## EXERCISES

1. A `UserProfile` class that validates input, calls the API and formats the display name: how many responsibilities, and how would you split it?
2. Which of your Flutter widgets fetch data, parse JSON and draw UI all in one place? Sketch the split.
3. Is a `Logger` class with `info`, `warn`, `error` violating SRP? Why or why not?

## REAL LIFE USES

- **Flutter**: widget (UI) / BLoC or ViewModel (logic) / repository (data) is SRP at the architecture level.
- **Helpers**: separate classes for formatting, validation and API calls instead of one giant `Utils`.