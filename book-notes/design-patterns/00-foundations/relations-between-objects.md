```
==============================================================
 DAY __  |  22/12/2026  |  RELATIONS BETWEEN OBJECTS  (Dive Into Design Patterns)
==============================================================
```

## IN MY OWN WORDS

Objects and classes relate to each other in six ways, listed **from weakest to strongest**:
**Dependency, Association, Aggregation, Composition, Implementation, Inheritance.**
The stronger the relation, the more A knows about B and the more a change in B can hurt A.

_(Rewrite each one-liner below in your own words after re-reading the page.)_

## UML DIAGRAM (renders on GitHub)

```mermaid
classDiagram
    class Payable {
        <<interface>>
        +pay()
    }
    Professor ..> Course : dependency
    Professor --> Student : association
    Department o-- Professor : aggregation
    University *-- Department : composition
    Professor ..|> Payable : implementation
    Professor --|> Person : inheritance
```

| Relation | Arrow | Meaning in one line |
|---|---|---|
| Dependency | `A - - -> B` (dashed) | A uses B briefly; changing B may break A |
| Association | `A ---> B` (solid) | A keeps a reference to B and uses it |
| Aggregation | `A <>---> B` (hollow diamond) | A is made of B, but B can live without A |
| Composition | `A <#>---> B` (filled diamond) | A is made of B, and B dies with A |
| Implementation | `A - - -|> B` (dashed, hollow triangle) | A provides the methods an interface B declares |
| Inheritance | `A ---|> B` (solid, hollow triangle) | A inherits B's interface and code, can extend it |

## EACH RELATION WITH AN EXAMPLE

**1. Dependency (weakest)**: `Professor` uses a `Course` only inside one method. Nothing is stored. If `Course` changes, `Professor` may break.
```dart
class Professor {
  void announce(Course c) => print('Today: ${c.title}'); // parameter only
}
```

**2. Association**: `Professor` keeps `Student`s in a field and interacts with them over time.
```dart
class Professor {
  final List<Student> students = []; // stored as a field
  void teach() => students.forEach((s) => print('Teaching ${s.name}'));
}
```

**3. Aggregation**: a `Department` is made of `Professor`s, but professors exist without it. They are created elsewhere and **passed in**.
```dart
class Department {
  final List<Professor> professors;
  Department(this.professors); // parts come from outside
}
```

**4. Composition**: a `University` is made of `Department`s that make no sense without it. It **creates and owns** them.
```dart
class University {
  final List<Department> departments = [Department([])]; // created inside
}
```

**5. Implementation**: `Professor` promises the methods declared by the `Payable` interface.
```dart
abstract interface class Payable { void pay(); }

class Professor implements Payable {
  @override
  void pay() => print('Salary sent');
}
```

**6. Inheritance (strongest)**: `Professor` is a `Person`. It gets Person's fields and methods and adds its own. A `Professor` can be used wherever a `Person` is expected.
```dart
class Person { final String name; Person(this.name); }

class Professor extends Person {
  Professor(super.name);
  void teach() => print('$name teaches');
}
```

## CORRECTIONS / THINGS TO TIGHTEN

1. **Dependency vs association**: both mean "A uses B". Dependency is temporary (parameter, local variable). Association is lasting (stored in a field).
2. **Aggregation vs composition** is the confusing pair. Ask: *if I delete A, does B still make sense?* Yes = aggregation, no = composition. Another sign is who creates B: passed in from outside = aggregation, created inside by A = composition.
3. **Nesting in the book's chart**: aggregation is a special kind of association, and composition is a special kind of aggregation. Likewise inheritance is a special kind of implementation, because it inherits the interface too.
4. **Diamond and triangle sides**: the diamond sits on the *whole* side (A), and the hollow triangle points at the *parent or interface* (B).
5. **Dart limits**: Dart is garbage collected, so no language rule enforces "B dies with A". Aggregation vs composition is a design decision shown by who creates the object, not something the compiler checks.
6. **Why strongest matters**: inheritance couples A to B's internals the most, which leads to the later principle "favor composition over inheritance".

## WHY

- Knowing the relation tells you how risky a change is: changing B hurts A more as the relation gets stronger.
- Design patterns are described using these relations, so UML diagrams in later chapters will be easy to read.
- Choosing the weakest relation that works keeps code loosely coupled.

## EXERCISES

1. A `Car` and its `Engine`: aggregation or composition? What if engines are sold separately?
2. A `Playlist` and its `Song`s: which relation, and why?
3. A `Cart` that calls `PaymentService.charge(total)` inside one method: which relation?
4. Draw the diagram above by hand, marking the diamond and triangle sides.

## STILL CONFUSING

- _(fill in after re-reading)_
- Suggested to check: is a Flutter `State` object composed by its `StatefulWidget`, or just associated?

## REAL LIFE USES

- **Dependency**: a widget method that takes a `BuildContext` parameter and uses it once.
- **Association**: a BLoC or ViewModel holding a reference to a repository.
- **Aggregation**: a screen receiving a list of items from its parent and showing them.
- **Composition**: a `State` class creating and disposing its own `AnimationController` in `initState` / `dispose`.
- **Implementation / Inheritance**: `implements` for repository interfaces, `extends StatelessWidget` for screens.