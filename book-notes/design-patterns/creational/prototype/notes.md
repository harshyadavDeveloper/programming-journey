```
==============================================================
 DAY __  |  31/12/2026  |  PROTOTYPE  (Creational)
==============================================================
```

## IN MY OWN WORDS

Prototype lets us create copies of existing objects without making our code dependent on their classes. In a game with an NPC, if I need 100 NPCs I don't write `NPC n1 = new NPC()` a hundred times. I create one object and make copies of it, and that first object acts as the base. Real life analogy: a cell dividing into identical copies of itself (mitotic division).

## PROBLEM IT SOLVES

To copy an object from the outside you must know its class, and you can't see its private fields, so an exact copy is often impossible. Sometimes you only hold an interface type and don't even know which class to create. Building a fresh object can also be slow (loading data, parsing, network).

**Intent (book)**: let you copy existing objects **without making your code depend on their classes**.

**Solution**: delegate copying to the objects themselves. A common interface declares `clone()`, and each object knows how to copy itself, private fields included.

## CORRECTIONS / THINGS TO TIGHTEN

Your understanding is right, and the mitosis analogy is exactly the one the book uses: the original cell is the prototype and takes an active part in making the copy. Refinements:

1. **Memory: cloning does not save it.** A clone is a separate object, so 100 clones use about as much memory as 100 `new`s. The memory-saving pattern is **Flyweight**. Real benefits of Prototype:
   - **Time**: skip an expensive setup (loading config, network) by copying a ready-made object.
   - **No repeated setup code**: configure once, then clone and tweak.
   - **No dependency on the class**: you only call `clone()` on the interface.
2. **Who does the copying**: the object itself, through `clone()` from a shared interface. The client never writes `new Npc(...)` or reads private fields.
3. **Shallow vs deep copy is the big gotcha.** A shallow copy shares nested objects (lists, weapons) with the original, so changing one NPC's inventory changes the original too. A correct `clone()` copies nested mutable objects (deep copy). `dart run prototype.dart` shows the bug.
4. **Prototype registry**: a map of ready-made prototypes by name (`'goblin'`, `'orc'`). `create('goblin')` returns a clone. Handy for presets.
5. **Dart has no built-in `clone()`.** Common ways: a copy constructor, `List.of(...)` / `Map.of(...)` (shallow copies), and the `copyWith` idiom.
6. **`copyWith`** (`TextStyle.copyWith`, `ThemeData.copyWith`) is "copy, then change a few fields". It is Prototype in spirit, though usually without a shared `clone()` interface.
7. **Immutable objects need no cloning.** If every field is `final` and deeply immutable, you can share the same instance instead of copying.

## STRUCTURE

```mermaid
classDiagram
    class Prototype {
        <<interface>>
        +clone()
    }
    Npc ..|> Prototype
    Client --> Prototype : calls clone()
    NpcRegistry o-- Npc : stores prototypes
```

| Role                | In the example                                           |
| ------------------- | -------------------------------------------------------- |
| Prototype interface | `Prototype<T>` with `clone()`                            |
| Concrete prototype  | `Npc` (copies itself, deep)                              |
| Client              | `main()`, which calls `clone()` and never `new Npc(...)` |
| Registry (optional) | `NpcRegistry`                                            |

## CODE

Full runnable example is in `prototype.dart` (run with `dart run prototype.dart`). It shows the expensive rebuild vs clone, deep copy, the shallow-copy bug, the registry and `copyWith`. The heart of the pattern:

```dart
abstract interface class Prototype<T> { T clone(); }

class Npc implements Prototype<Npc> {
  @override
  Npc clone() => Npc(name, health, weapon.copy(), List.of(inventory)); // deep
}
final army = List.generate(100, (i) => proto.clone()..name = 'Goblin ${i + 1}');
```

## WHEN NOT TO USE

- Simple objects: a plain constructor is easier.
- Objects with circular references: cloning them correctly is tricky.
- Deeply immutable objects: just share them.
- Pros (book): clone without coupling to concrete classes, skip repeated initialization, build complex presets conveniently, an alternative to inheritance for configuration presets. Con: cloning complex objects with circular references is tricky.

## RELATED PATTERNS

- **Factory Method**: many designs start with it and evolve toward Prototype. Factory Method is based on inheritance but needs no init step; Prototype avoids inheritance but needs the clone to be initialized.
- **Abstract Factory**: can be built on Prototype instead of factory methods.
- **Command**: Prototype can save copies of commands to a history.
- **Composite / Decorator**: designs with big structures benefit from cloning them instead of rebuilding.
- **Flyweight**: the pattern that actually saves memory across many similar objects.

## WHY

- Create complex objects quickly from a configured example.
- Client code depends on an interface, not on concrete classes.
- Presets (a goblin, an orc) become data you clone, not code you repeat.

## EXERCISES

1. Fix `ShallowNpc.clone()` so it is a deep copy.
2. Register an `orc` in `NpcRegistry` and create three from it.
3. Add `Npc copyWith({String? name, int? health})`. When would you prefer it over `clone()`?
4. Why don't 100 clones save memory compared to 100 `new`s? Which pattern does, and how?

## STILL CONFUSING

- _(fill in after re-reading)_
- Suggested to check: how do you deep-copy objects that refer to each other (circular references)?

## REAL LIFE USES

- **Flutter**: `TextStyle.copyWith`, `ThemeData.copyWith` and model `copyWith` methods (including those generated by `freezed`).
- **Dart collections**: `List.of`, `Map.of` and spread `[...list]` make shallow copies.
- **Apps**: a "Duplicate" button on a task, template or form; game entities; document templates.
