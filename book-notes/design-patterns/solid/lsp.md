```
==============================================================
 DAY __  |  24/12/2026  |  SOLID 3/5: LISKOV SUBSTITUTION PRINCIPLE (LSP)
==============================================================
```

## IN MY OWN WORDS

**When you extend a class, objects of the subclass must be usable in place of objects of the parent class without breaking the code that uses the parent.**

In plain words: a subclass can add, but it must not break what the parent promised.

_(The rule above is from the book. After re-reading, write it in your own words here.)_

## EXAMPLE

This is the Penguin problem from the pillars note. `Penguin extends Bird` inherits `fly()` and throws an error. Any code that loops over birds and calls `fly()` now crashes, so Penguin is **not substitutable** for Bird. The fix is to give `fly()` only to birds that can fly.

```mermaid
classDiagram
    Bird <|-- FlyingBird
    Bird <|-- Penguin
    FlyingBird <|-- Eagle
```

## CODE

Full bad + good versions are in `lsp.dart` (run with `dart run lsp.dart`). The bad one crashes at runtime, and the good one makes the mistake a compile error:

```dart
abstract class FlyingBird extends Bird { void fly(); }
void makeAllFly(List<FlyingBird> birds) {}   // Penguin can't be passed in
```

## CHECKLIST: is my subclass safe to substitute? (from the book)

1. Method **parameter types** must match the parent's or be more general.
2. **Return type** must match the parent's or be a subtype.
3. Must not throw **exception types** the parent method isn't expected to throw (the Penguin bug).
4. Must not make **pre-conditions stricter** (demanding more from the caller).
5. Must not make **post-conditions weaker** (promising less to the caller).
6. Must keep the parent's **invariants** (rules that always hold, like "balance never negative").
7. Must not modify the parent's **private state** in ways the parent doesn't expect.

## THINGS TO WATCH

1. **The test**: "wherever I use `Parent`, would swapping in `Child` surprise me?" If yes, the inheritance is wrong.
2. **"Is-a" in real life is not always "is-a" in code.** A penguin is a bird in biology, but in code it is a bird that doesn't support the `fly()` contract.
3. **Throwing `UnsupportedError`, or an empty override, in a subclass method is the red flag.**
4. **Fixes**: restructure the hierarchy (above), use composition, or split into smaller interfaces.
5. LSP is what makes polymorphism safe: the "bag of animals" loop only works if every animal honors the contract.

## WHY

- Code written against the parent type keeps working with every subclass.
- No hidden `if (x is Penguin)` checks to protect callers.
- It gives the rules for deciding when inheritance is the right tool.

## EXERCISES

1. A `Square extends Rectangle` where setting width also sets height: which checklist item breaks, and why?
2. Add `Ostrich` to `lsp.dart`: where does it go in the hierarchy?
3. Find a subclass in your code that overrides a method with `throw` or empty body. Is it an LSP violation?

## STILL CONFUSING

## REAL LIFE USES

- **Flutter**: any custom `Widget` or `State` can replace the base type in the framework's code, because it keeps the `build` contract.
- **Repositories**: a `FakeRepository` for tests must behave like the real one, or tests prove nothing.
