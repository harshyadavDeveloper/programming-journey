```
==============================================================
 DAY __  |  30/12/2026  |  BUILDER  (Creational)
==============================================================
```

## IN MY OWN WORDS

Builder is used to make a complex object step by step.

_(Add more in your own words after re-reading. Below I fill in the rest of the idea.)_

## PROBLEM IT SOLVES

Some objects need many fields and nested parts set up one by one. Two bad options appear:

- **A giant constructor** with many parameters, most of them unused: `BadPizza('large', true, false, true, 'thin')`. Nobody can read that call.
- **A subclass for every combination** (a house with a pool, a house with a garage...), which explodes into many classes.

**Intent (book)**: construct complex objects **step by step**, and let the **same construction code produce different representations** of the object.

## CORRECTIONS / THINGS TO TIGHTEN

Your one line is right, but it is only half of the intent. Refinements:

1. **The missing half**: the same steps can produce **different results** (a text report and an HTML report from the same process). That is why Builder and Director exist.
2. **Move construction out of the class** into separate **builder** objects. The product class stays simple, and you call only the steps you need.
3. **The parts**:
   - **Builder interface**: the steps (`addTitle`, `addRow`).
   - **Concrete builders**: do the steps their own way (text vs HTML).
   - **Director** (optional): knows the **order** of steps and reuses them. It hides construction details from the client.
   - **Product**: what comes out. Different builders may produce unrelated types, so `getResult()` is not in the interface.
   - The client gets the result **from the builder**, not from the director.
4. **Dart honesty**: named optional parameters (`{required this.size, this.cheese = false}`) already fix the "too many parameters" problem. So in Dart you need a Builder **less often** than in Java. Reach for it when there are ordered steps, validation before the object is valid, different representations, or tree-like structures.
5. **Flutter name trap**: `ListView.builder`, `FutureBuilder`, `StreamBuilder` and `Builder` are **not** this pattern. They are callbacks that build widgets lazily. Real builders in Dart: `ParagraphBuilder` and `SceneBuilder` (`dart:ui`), where you add things step by step and call `build()`. `StringBuffer` is builder-like too.
6. **Method chaining** (`.size('large').addCheese()`, each step returning `this`) is a common variant, and `build()` is the single place to validate. Dart's cascade operator `..` gives light chaining but has no final validation step.
7. **Builder vs Abstract Factory**: Abstract Factory returns a product **immediately**. Builder lets you run **extra steps** before you fetch the product.

## STRUCTURE

```mermaid
classDiagram
    class ReportBuilder {
        <<interface>>
        +reset()
        +addTitle(title)
        +addRow(label, value)
    }
    TextReportBuilder ..|> ReportBuilder
    HtmlReportBuilder ..|> ReportBuilder
    ReportDirector --> ReportBuilder : calls steps in order
```

| Role              | In the example                                     |
| ----------------- | -------------------------------------------------- |
| Builder interface | `ReportBuilder`                                    |
| Concrete builders | `TextReportBuilder`, `HtmlReportBuilder`           |
| Director          | `ReportDirector` (defines the step order)          |
| Product           | the finished report string (and `Pizza` in Part A) |

## CODE

Two runnable examples are in `builder.dart` (run with `dart run builder.dart`):

- **Part A**: `PizzaBuilder`, a fluent builder with a validating `build()`, next to the bad constructor and Dart's named-parameter alternative.
- **Part B**: `ReportDirector` + two builders producing different outputs from the same steps.

```dart
final pizza = PizzaBuilder().size('large').crust('thick').addCheese().build();
director.buildSalesReport(htmlBuilder);   // same steps...
print(htmlBuilder.getResult());           // ...different representation
```

## WHEN NOT TO USE

- Few fields: a plain constructor or Dart named parameters is simpler.
- No ordered steps and no validation: a Builder is extra classes for nothing.
- Pros (book): step-by-step construction (can be deferred or recursive), same code for many representations, construction logic isolated (SRP). Con: more classes, so more complexity.

## RELATED PATTERNS

- **Factory Method / Abstract Factory**: many designs start with Factory Method and evolve toward Builder (or Abstract Factory, Prototype) when they need more flexibility.
- **Composite**: Builder is handy for constructing Composite trees.
- **Bridge**: can be combined with Builder (director as abstraction, builders as implementations).
- **Singleton**: builders (like factories) can be implemented as Singletons.

## WHY

- Call sites read like sentences instead of a row of anonymous values.
- Validation happens in one place (`build()`), so half-made objects never escape.
- One process, many outputs: add a Markdown builder without touching the director.

## EXERCISES

1. Add a `MarkdownReportBuilder`. Which existing classes change?
2. Add `addExtraCheese(int count)` to `PizzaBuilder` and reject a negative count in `build()`.
3. Rewrite `Pizza` with Dart named parameters. When is the Builder still better?
4. Is `ListView.builder` the Builder pattern? Explain in two lines.

## STILL CONFUSING

- _(fill in after re-reading)_
- Suggested to check: is the Director really needed when I only have one builder?

## REAL LIFE USES

- **Flutter / dart:ui**: `ParagraphBuilder` (`pushStyle`, `addText`, `build`) and `SceneBuilder`.
- **Dart core**: `StringBuffer` collects pieces step by step and gives the final string.
- **Everyday code**: query builders, HTTP request builders (headers, params, body, then `build()`), and report or PDF generators.
