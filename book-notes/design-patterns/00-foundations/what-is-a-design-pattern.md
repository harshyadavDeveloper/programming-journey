```
==============================================================
 DAY __  |  22/12/2026  |  WHAT'S A DESIGN PATTERN?  (Dive Into Design Patterns)
==============================================================
```

## IN MY OWN WORDS

A design pattern is a solution to a commonly occurring problem, like a premade blueprint.

**Pattern vs algorithm**: people mix these up.

- An **algorithm** is like a cooking recipe: you follow the steps strictly.
- A **pattern** is like a blueprint: it describes the problem and the end solution, but the exact steps to build it are up to me.

A pattern description mostly has **intent, motivation and structure**.

Patterns fall into 3 groups: **creational, structural, behavioral**.

## CORRECTIONS / THINGS TO TIGHTEN

Your understanding is correct. Refinements:

1. **Blueprint means customizable, not copy-paste.** You can't download a pattern like a library. You follow the idea and fit it to your own program. That is why the same pattern looks different in Dart, Java and JavaScript.
2. **The recipe vs blueprint picture, made precise**: an algorithm has a _fixed sequence of actions_ that reaches a goal (binary search). A pattern describes the _result and its features_ (which classes, what responsibilities, how they talk), and leaves the order of steps to you.
3. **The three parts of a pattern description**:
   - **Intent**: what the pattern does and what problem it solves, in one or two lines.
   - **Motivation**: a concrete problem that shows _why_ the pattern is needed, before the solution.
   - **Structure**: the classes, their relations and roles, usually as a UML diagram (the same arrows you learned in Relations Between Objects).
   - The book also adds a **code example**. Many pattern pages in the catalog further list applicability, how to implement it, pros and cons, and relations with other patterns.
4. **The three groups, defined**:
   - **Creational**: different ways of _creating objects_, giving flexibility and reuse of existing code.
   - **Structural**: how to _assemble objects and classes into larger structures_ while keeping them flexible and efficient.
   - **Behavioral**: effective _communication and assignment of responsibilities_ between objects.
     Quick memory trick: **Creational = making, Structural = assembling, Behavioral = interacting.**
5. **Patterns also differ in scale**: _idioms_ are small and language-specific (a `?.` null-aware chain in Dart), _design patterns_ sit in the middle (this book), and _architectural patterns_ are the largest (Clean Architecture, MVVM). Don't confuse the three levels.
6. **A pattern is not always the answer.** The goal is to recognize a recurring problem, not to force a pattern into code that doesn't need one. A pattern also gives teammates a shared vocabulary ("use a Strategy here").

## EXAMPLE

**Algorithm: fixed steps.** Binary search on a sorted list:

```
1. Look at the middle element.
2. If it equals the target, stop.
3. If the target is smaller, repeat on the left half. Otherwise on the right half.
```

**Pattern: a blueprint with freedom.** Observer says: "a subject keeps a list of subscribers and notifies them when it changes". How you build that is your choice: callbacks, Streams, `ChangeNotifier`.

```
  Algorithm (recipe)                 Pattern (blueprint)
  step 1 -> step 2 -> step 3         "Subject notifies Observers"
  (order is fixed)                   (how you build it is up to you)
```

## CODE

The same Observer blueprint built two different ways in Dart:

```dart
// Version 1: plain callbacks
class Button {
  final List<void Function()> _listeners = [];
  void subscribe(void Function() f) => _listeners.add(f);
  void click() => _listeners.forEach((f) => f());
}

// Version 2: Dart Streams
class Button2 {
  final _controller = StreamController<void>.broadcast();
  Stream<void> get onClick => _controller.stream;
  void click() => _controller.add(null);
}
```

Both follow the pattern (a subject notifies subscribers), but the code differs. An algorithm like binary search would be written almost the same way every time.

## WHY

- **Proven solutions**: others already hit and solved the same problem, so I avoid reinventing weaker designs.
- **Shared vocabulary**: I can say "Observer" or "Factory" and my team understands the whole design.
- **Better design instincts**: patterns teach the principles behind them (encapsulate what varies, program to an interface).
- **Easier to read other people's code**: Flutter and Dart libraries use patterns everywhere.

## PATTERN CATALOG (the 22 patterns, by group)

```
Creational   Factory Method, Abstract Factory, Builder, Prototype, Singleton
Structural   Adapter, Bridge, Composite, Decorator, Facade, Flyweight, Proxy
Behavioral   Chain of Responsibility, Command, Iterator, Mediator, Memento,
             Observer, State, Strategy, Template Method, Visitor
```

This matches the folders in the repo, so each pattern note lives under its group.

## EXERCISES

1. Is "sort a list with merge sort" an algorithm or a pattern? Why?
2. Name three Flutter classes or features you use that follow a pattern. Which group is each?
3. Write the intent of Singleton in one sentence, in your own words (peek ahead, then check yourself).
4. Which group would you put "notify screens when data changes" in?

## STILL CONFUSING

- _(fill in after re-reading)_
- Suggested to check: where does a pattern end and an architecture (like MVVM) begin?

## REAL LIFE USES

- **Observer**: `ChangeNotifier`, `ValueNotifier` and Streams.
- **Composite**: the widget tree, where widgets contain widgets.
- **Decorator**: wrapping widgets with `Padding` or `Opacity`.
- **Strategy**: passing a different function or callback to change behavior.
- **Factory Method**: `StatefulWidget.createState()`, where each widget subclass decides which `State` to create. (Dart `factory` constructors are a related idea, closer to a Simple Factory.)
