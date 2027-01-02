```
==============================================================
 DAY __  |  01/01/2027  |  SINGLETON  (Creational)
==============================================================
```

## IN MY OWN WORDS

Singleton lets us create only one instance of a class and gives shared access to that instance across the project. It needs a private constructor, a private static instance, and a static method that returns the singleton class and creates the instance. It violates the Single Responsibility Principle because it does two things: it controls creating the instance and it provides global access to it.

Use cases: a logger, a database connection class, or a config shared by the whole project.

Where not to use it: in a multiplayer game, players should not share one instance. Each player should be different.

## PROBLEM IT SOLVES

Two problems solved at once (book):

1. **Exactly one instance.** Some things must exist once: a database connection, a shared file. A second instance would break the shared resource.
2. **A global access point.** Safer than a global variable, because nobody can overwrite the instance by accident.

**Intent (book)**: ensure a class has **only one instance**, and provide a **global access point** to it.

## CORRECTIONS / THINGS TO TIGHTEN

Your understanding is correct, including the SRP point. Refinements:

1. **The steps, in order**: private constructor, private static field that holds the instance, and a static method (`getInstance()`) that creates it on the first call and returns the same one afterwards.
2. **In Dart this is a `factory` constructor.** Remember the Factory Method note: a `factory` constructor may return an existing object. `AppLogger()` looks like a normal constructor but always returns the same instance. Static fields in Dart are also created **lazily**, on first use.
3. **SRP is not the only downside.** The book also lists:
   - it can **hide bad design**, because every class can reach it, so components know too much about each other
   - it is **hard to unit test**: the constructor is private and static methods can't be overridden, so faking it is difficult
   - it needs **special care with multiple threads**
     Many developers call it an anti-pattern for these reasons. The book still explains it, and it is worth knowing both sides.
4. **Use cases**: "data connection" means the **database connection** (the book's own example). Logger and shared config are common, but they are exactly the ones that hurt testing, so prefer **one shared instance passed in** over global access (see Fix below).
5. **Your multiplayer game reasoning is right.** A `Player` has its own state, so each must be separate. The rule: use a Singleton only when the domain **requires exactly one** (a shared resource), not when it is merely convenient. In a game, good candidates are things like an audio manager or asset cache, never players.
6. **Singleton vs static class.** A Singleton is an **object**: it can implement an interface, be passed around and be faked. A class with only static methods can't.
7. **Dart gotcha: one singleton per isolate.** Isolates do not share memory, so a background isolate (`compute`, `Isolate.run`) builds its **own** instance. `singleton.dart` shows it.
8. **Threads**: within one isolate Dart is single-threaded, so the classic double-checked locking worry mostly disappears.

## FIX FOR TESTABILITY

Keep **one** shared instance but stop reaching for it globally. Create it once (for example in `main()`), and pass it to the classes that need it through the constructor, typed as an interface (`Logger`). Tests pass a `FakeLogger`. This is Dependency Inversion from the SOLID notes. In Flutter this is what `get_it` (`registerLazySingleton`) and a Provider at the app root do.

## STRUCTURE

```mermaid
classDiagram
    class Singleton {
        -Singleton instance
        -Singleton()
        +getInstance() Singleton
    }
    Singleton --> Singleton : holds the one instance
    Client --> Singleton : calls getInstance()
```

| Part                    | In the example                     |
| ----------------------- | ---------------------------------- |
| Private constructor     | `AppLogger._internal()`            |
| Private static instance | `static final AppLogger _instance` |
| Access point            | `factory AppLogger() => _instance` |

## CODE

Full runnable example is in `singleton.dart` (run with `dart run singleton.dart`). It shows two plain loggers vs one singleton, lazy creation, the testability problem with its fix, and the isolate gotcha. The heart of the pattern:

```dart
class AppLogger implements Logger {
  AppLogger._internal();
  static final AppLogger _instance = AppLogger._internal();
  factory AppLogger() => _instance;   // always the same object
}
```

## WHEN NOT TO USE

- Objects with their own state (players, users, screens): they must be separate instances.
- Only because it is convenient to reach from anywhere: pass the instance in instead.
- When you need easy unit tests: inject an interface.
- Pros (book): exactly one instance, a global access point, created only on first use. Cons: violates SRP, can mask bad design, needs care with threads, hard to unit test.

## RELATED PATTERNS

- **Facade**: a facade class can often become a Singleton, since one facade object is enough.
- **Flyweight**: looks like Singleton if you reduce all shared state to one object, but a Flyweight can have many instances with different shared state and is **immutable**, while a Singleton can be mutable.
- **Abstract Factory, Builder, Prototype**: can all be implemented as Singletons.

## WHY

- One shared resource, with no risk of two copies drifting apart.
- Created only when first needed.
- Knowing the downsides helps you choose injection over global access.

## EXERCISES

1. Make `PlainLogger` a Singleton. What are the three parts you add?
2. Write a `ConfigService` Singleton that "loads" its settings only once and prints when it loads.
3. Change `BadCheckout` so a test can replace the logger. What changed?
4. Why does the other isolate see a count of 0? What would you do if both isolates must share a log?
5. Is `Player` a Singleton candidate in a single-player game? What about `GameSettings`?

## STILL CONFUSING

- _(fill in after re-reading)_
- Suggested to check: when is a Singleton the right call and when is injection better?

## REAL LIFE USES

- **Flutter / Dart**: `WidgetsBinding.instance`, `FirebaseAuth.instance` and `SharedPreferences.getInstance()` are Singleton-style access points.
- **Service locators**: `get_it`'s `registerLazySingleton` gives one instance without writing the pattern by hand.
- **Typical candidates**: loggers, database connections, app config, caches.
