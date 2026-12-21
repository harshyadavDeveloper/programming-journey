```
==============================================================
 DAY __  |  21/12/2026  |  OOP BASICS  (Dive Into Design Patterns)
==============================================================
```

## IN MY OWN WORDS

OOP is a paradigm based on wrapping pieces of data, and the behavior related to that data, into bundles called **objects**. Objects are constructed from **blueprints** that a programmer defines, called **classes**.

I also covered **UML diagrams** and **class hierarchies**:

- Started with a `Cat` class with the fields it needs.
- Then needed a `Dog` too, and noticed Cat and Dog share a lot of properties.
- So I extracted a common `Animal` class and made both Cat and Dog extend it.
- The book hinted we could go even further, extracting `Organism` so both animals and plants extend it. This was just an idea to show how far hierarchies can go.

## CORRECTIONS / THINGS TO TIGHTEN

- **UML** = **Unified Modeling Language**. It is a standard way to draw software structure (classes, fields, methods and how they relate) as diagrams.
- **Class vs object**: a class is the blueprint, an object is one real thing built from it (an _instance_). `Cat` is a class, my cat "Tom" is an object. This distinction is the core of the chapter.
- **Data = state, behavior = methods.** The data stored in an object is its _state_ (fields / attributes). The behavior is its _methods_. The definition above is exactly this: state + behavior bundled together.
- **Class hierarchy vocabulary**: `Animal` is the **superclass** (parent), `Cat` and `Dog` are **subclasses** (children). A subclass _inherits_ the fields and methods of its parent and can add its own or _override_ the parent's.
- **The extraction direction**: we did not design `Animal` first. We noticed duplication across `Cat` and `Dog`, then moved the shared parts **up** into a parent. This is "extracting a superclass", and the shared code now lives in one place.
- **"extends it for 2 cats"**: this part of my notes is unclear. If it means creating two cat _objects_, those are two instances of one class. If it means making subclasses, that is a different thing. Worth rechecking the page.
- **Organism**: yes, only an idea in the chapter. A caution for later: deeper hierarchies are not always better. Each extra level couples subclasses more tightly to parents, which links to the "favor composition over inheritance" principle coming later in the book.

## EXAMPLE

```
        Organism            <- common to animals AND plants
        /      \
    Animal     Plant
    /    \
  Cat    Dog
```

Each level holds what is shared by everything below it:

- `Organism`: is alive, breathes
- `Animal`: name, age, weight, eats, makes a sound
- `Cat` / `Dog`: only what is specific (color for a cat, fetch for a dog)

## CODE

```dart
// Step 1: before the hierarchy, Cat and Dog would each repeat name/age/weight/eat().
// Step 2: shared parts extracted upward.

class Organism {
  bool alive = true;
  void breathe() => print('breathing');
}

class Animal extends Organism {
  final String name;
  int age;
  double weight;

  Animal(this.name, this.age, this.weight);

  void eat() => print('$name is eating');
  void makeSound() => print('...'); // subclasses override this
}

class Cat extends Animal {
  String color;

  Cat(super.name, super.age, super.weight, this.color);

  @override
  void makeSound() => print('$name says meow');
}

class Dog extends Animal {
  Dog(super.name, super.age, super.weight);

  @override
  void makeSound() => print('$name says woof');

  void fetch() => print('$name fetches the ball');
}

class Plant extends Organism {
  void photosynthesize() => print('making food from sunlight');
}

void main() {
  final tom = Cat('Tom', 3, 4.2, 'grey'); // tom is an OBJECT (instance of Cat)
  final rex = Dog('Rex', 5, 20.0);        // rex is another object

  tom.eat();        // inherited from Animal
  tom.breathe();    // inherited from Organism, two levels up
  tom.makeSound();  // overridden in Cat
  rex.fetch();      // only Dog has this
}
```

## WHY

- **No duplicated code**: shared fields/methods live in one place. Fix a bug in `Animal.eat()` once and every animal gets the fix.
- **Easy to extend**: adding `Bird` means extending `Animal` and writing only what is new.
- **Models how we think**: "a cat _is an_ animal" maps directly to code (the _is-a_ relationship).
- **Bundling data with behavior**: related things stay together instead of being scattered across the codebase.

## EXERCISES

1. Add a `Bird` class extending `Animal` with a `fly()` method. What breaks conceptually when you add `Penguin`?
2. Add a `Fish` class. Does `makeSound()` still make sense for every `Animal`?
3. Draw the hierarchy above as a UML class diagram (class boxes with fields and methods).
4. Create three `Cat` objects and print each one's `makeSound()`. Which parts are shared and which are per-object state?

## REAL LIFE USES

- **Flutter**: the widget system is a class hierarchy. `StatelessWidget` and `StatefulWidget` both extend `Widget`, and your own screens extend those.
- **Dart itself**: every class implicitly extends `Object`, the same idea as the `Organism` at the top of the tree.
- **Exceptions**: `FormatException`, `StateError` and others share parent types, so a single `catch` can handle a whole family.
