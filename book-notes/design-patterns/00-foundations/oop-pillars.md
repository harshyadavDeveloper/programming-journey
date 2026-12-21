```
==============================================================
 DAY __  |  21/12/2026  |  PILLARS OF OOP  (Dive Into Design Patterns)
==============================================================
```

## IN MY OWN WORDS

OOP rests on four pillars: **A.P.I.E.** = Abstraction, Polymorphism, Inheritance, Encapsulation.

- **Abstraction**: a model of a real-world object limited to a specific context. It keeps the relevant details with high accuracy and omits the rest (airplane example).
- **Encapsulation**: make things private and expose a simple interface. To drive a car I insert the key and press a button; wiring and engine start happen under the hood.
- **Inheritance**: build classes on top of existing ones for code reuse. Consequences: the subclass keeps the parent's interface (I can't hide inherited methods), must implement all abstract methods even if they make no sense, and most languages allow one parent but many interfaces.
- **Polymorphism**: `makeSound` is abstract in `Animal` and each subclass implements it. In a bag of animals, each one makes its own sound when cuddled and the loop doesn't know which is which. It is the ability to detect the real class of an object and call its implementation even when the type is unknown in the current context. Objects "pretend" to be a class they extend or an interface they implement.

## CORRECTIONS / THINGS TO TIGHTEN

Your understanding is accurate; these are refinements:

1. **Abstraction is not encapsulation.** Abstraction decides _what to model_ for a context (a simulator's airplane differs from a booking app's airplane). Encapsulation _hides_ details of what you modeled. Your car example is encapsulation.
2. **Access levels**: private (own class), protected (class + subclasses), public (everyone). **Dart** has no `protected`, and `_name` is private to the _file_, not the class.
3. **"Interface" has two meanings**: an object's public methods, and a language construct of method signatures only. In Dart every class is also an implicit interface, and mixins (`with`) give reuse beyond single inheritance.
4. **Penguin problem**: `Penguin extends Bird` inherits `fly()` and can't remove it. This leads to the Liskov Substitution Principle later.
5. **Dynamic dispatch** is the mechanism behind polymorphism: the real class, not the declared type, picks the method at runtime. The loop has no `if (a is Cat)` checks, so adding `Duck` changes nothing.
6. **UML legend**: dashed line + empty triangle = implements an interface; simple arrow = uses; `«interface»` boxes hold only methods. Also, an abstract `makeSound()` is better than the default I gave `Animal` in `oop-basics.md`.

## EXAMPLE

`Airport` accepts any `FlyingTransport`. It doesn't care whether a helicopter, airplane or gryphon arrives.

```
 Airport ---uses---> «interface» FlyingTransport
                     + fly(origin, destination, passengers)
                           ^
             - - - - - - - + - - - - - - -     (implements)
             |             |               |
        Helicopter      Airplane    DomesticatedGryphon
```

## CODE

```dart
// ABSTRACTION: same airplane, two contexts
class SimAirplane {            // flight simulator: physics matters
  double speed = 0, altitude = 0, heading = 0;
}

class BookableFlight {         // booking app: seats matter
  final String number;
  final List<String> freeSeats;
  BookableFlight(this.number, this.freeSeats);
}

// ENCAPSULATION (own file; Dart privacy is per file)
class Car {
  bool _engineOn = false;

  void start() {               // public interface
    _checkBattery();
    _engineOn = true;
  }

  bool get isRunning => _engineOn;

  void _checkBattery() => print('checking battery...');  // hidden detail
}

// INHERITANCE
class Bird {
  void fly() => print('flying');
}

class Eagle extends Bird {}

class Penguin extends Bird {}  // inherits fly() though it makes no sense

// POLYMORPHISM
abstract class Animal {
  void makeSound();
}

class Cat extends Animal {
  @override
  void makeSound() => print('Meow!');
}

class Dog extends Animal {
  @override
  void makeSound() => print('Woof!');
}

// POLYMORPHISM via interface (the UML diagram)
abstract interface class FlyingTransport {
  void fly(String origin, String destination, int passengers);
}

class Helicopter implements FlyingTransport {
  @override
  void fly(String origin, String destination, int passengers) =>
      print('Helicopter: $origin -> $destination');
}

class Airplane implements FlyingTransport {
  @override
  void fly(String origin, String destination, int passengers) =>
      print('Airplane: $origin -> $destination');
}

class Airport {
  void accept(FlyingTransport v) => v.fly('Sky', 'Airport', 2); // any type works
}

void main() {
  for (final a in <Animal>[Cat(), Dog()]) {
    a.makeSound(); // Meow! then Woof! (no if/else)
  }
  Airport().accept(Helicopter());
  Airport().accept(Airplane());
}
```

## WHY

- **Abstraction** keeps classes focused on what the context needs.
- **Encapsulation** lets internals change without breaking users of the class.
- **Inheritance** removes duplicated code and expresses "is-a".
- **Polymorphism** lets one piece of code work with many types, and new types plug in without editing existing code. Most patterns build on this.

## EXERCISES

1. Add a `Duck` to the bag. Does the loop change? Why not?
2. Replace `if (a is Cat) ... else if (a is Dog) ...` with polymorphism.
3. Fix `Penguin`: how can only flying birds get `fly()`? (Hint: interface.)
4. In a bank account class, what is private and what is public? Which pillar is that?

## STILL CONFUSING

- _(fill in after re-reading)_
- Suggested to check: abstract class vs interface, and when to use which

## REAL LIFE USES

- **Polymorphism**: `Column(children: [Text(), Icon(), MyCard()])` takes `List<Widget>`; Flutter calls `build` without knowing the real type.
- **Inheritance**: your screens extend `StatelessWidget` / `StatefulWidget`.
- **Encapsulation**: a `State` class keeps a private `_counter` and changes it only through `setState`.
- **Interfaces**: an abstract repository with remote and local implementations behind it.

## QUICK RECAP

| Pillar        | One line                                      | Dart hint                 |
| ------------- | --------------------------------------------- | ------------------------- |
| Abstraction   | Model only what the context needs             | classes, `abstract`       |
| Polymorphism  | Same call, behavior depends on the real class | `@override`, `implements` |
| Inheritance   | Build on existing classes                     | `extends`, `with`         |
| Encapsulation | Hide details behind a small interface         | `_private` (per file)     |
