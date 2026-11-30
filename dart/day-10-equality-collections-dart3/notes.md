# Day 10: Equality, Collections, Dart 3

## Default equality

- `==` on my own classes is **identity**: are these the same object in memory? `identical(a, b)` always asks that.
- Strings and numbers compare **by value**. `const` values share one instance (canonicalized).
- Lists, Sets and Maps compare by **identity** (they do have `==`/`hashCode`, but identity-based). `[1] == [1]` is false.

## Overriding == and hashCode

- Analogy: a Set/Map is a **wall of lockers**. `hashCode` = locker number (where to look), `==` = does the item inside really match.
- **Contract:** if `a == b`, then `a.hashCode == b.hashCode`.
- Override only `==`: equal objects get different hashes, so a **Set stores duplicates** and Map lookups can fail.
- Combine fields with `Object.hash(a, b)` (or `Object.hashAll`). Lint: `hash_and_equals`.
- **Mutable-field trap:** if a field used in `hashCode` changes after the object is in a Set/Map key, it's stored under its old hash and can't be found. Keep those fields `final`.
- Sets and Maps themselves compare by identity. Their **elements/keys** need consistent `==`/`hashCode`.

## Value equality without writing it by hand

- `Equatable` (list fields in `props`), `freezed` (generates `==`, `hashCode`, `copyWith`), records (built-in value equality).

## Why it matters in Flutter

- Bloc `emit` ignores a state equal to the current one. `ValueNotifier` notifies only when the new value differs.
- `context.select` compares the selected value with `==` and rebuilds the widget whose `build` called it. If the selector returns a **new list each time**, it rebuilds every time. Use a `Selector` widget to narrow the rebuild to a subtree.
- **Classic bug:** `state.items.add(x); emit(state.copyWith(items: state.items));` The new state holds the **same list instance**, so with Equatable the states are equal and `emit` is ignored. **Fix: a new list**, `[...state.items, x]`.
- **Opposite bug:** no `==` on the state, so every state is "different" and the UI rebuilds constantly.

## Immutability

- Immutable class: **all** fields `final`, `const` constructor when possible, updates via `copyWith` (creates a new object).
- `final list` only fixes the variable (list still mutable). `const [..]` is immutable. `List.unmodifiable(src)` is an unmodifiable **copy**. `UnmodifiableListView` is a read-only **view**.

## Collections

|                                     | List                         | Set                 | Map                 |
| ----------------------------------- | ---------------------------- | ------------------- | ------------------- |
| Holds                               | ordered items, duplicates ok | unique items        | key-value pairs     |
| Access                              | index                        | `contains`          | by key              |
| Needs consistent `==`/`hashCode` on | nothing                      | **elements**        | **keys**            |
| Order                               | insertion                    | insertion (default) | insertion (default) |

- A `List<T>` holds items of type `T`.
- Collection `if`/`for`/spread: `[0, if (flag) 1, for (final i in xs) i * 10, ...extra, ...?maybeNull]`.
- **Lazy:** `map`/`where` return lazy iterables. Work runs on each iteration (a `print` inside `map` runs again each time). Call `toList()` once to reuse.
- **`sort()` mutates in place** and returns `void`. **`List.from` is a shallow copy** (inner objects shared). `firstWhere` throws `StateError` without `orElse`.

## Dart 3

- **Record:** lightweight immutable bundle, e.g. return `(min, max)`. Destructure: `final (lo, hi) = minMax(list);`. Built-in value equality (fields that are lists/maps still compare by identity).
- **Patterns:** `final [first, ...rest] = list;`, `if (json case {'name': String name})`.
- **Sealed class:** closed set of subtypes in the same library (implicitly abstract). Gives an **exhaustive `switch`**: the compiler knows every subtype, so adding a new one without updating the switch is a compile error. Great for Bloc states (`Loading`, `Loaded`, `Failure`).

## Traps

- Override `==` without `hashCode`; mutable field in `hashCode`.
- `[1] == [1]` is false.
- Mutating a list in place and emitting the same state.
- Forgetting `map`/`where` are lazy; `List.from` is shallow; `sort()` mutates.
- `switch` on a sealed type with a missing case (compiler catches it).

## Open questions

-

## 60-second recap

- `==` is identity by default. Override `==` and `hashCode` **together** (equal objects need equal hashes), keep those fields final. Lists, Sets and Maps compare by identity.
- Equatable, freezed and records give value equality. Bloc's `emit` and `context.select` rely on it.
- Never mutate a list and re-emit it. Create a new one. Immutable classes use `final` fields and `copyWith`.
- `map`/`where` are lazy, `sort()` mutates, `List.from` is shallow.
- Records bundle values. `sealed` gives an exhaustive `switch`.

## Interview Q&A (Day 10)

**== and hashCode**

- Default `==` is identity (`identical`). String/int compare by value. Override `==` and `hashCode` **together**: Set/Map use the hash to find the "locker" and `==` to confirm.
- Only `==` overridden: equal objects have different hashes, so a Set stores duplicates and lookups can fail.

**Outputs (verified)**

- `P0(1,2) == P0(1,2)` false; `[1] == [1]` false; Set of `==`-only class has length **2**; Set with `==` + `hashCode` has length **1**.
- Lazy `map`: `created`, `map 1`, `2`, then `toList()` prints `map 1`, `map 2`, `map 3`, `[2, 4, 6]`. No caching, so `map 1` runs twice.

**Mutable fields in hashCode:** if they change while the object is in a Set/Map key, it's stored under the old hash and can't be found. Keep them `final`. Equatable: extend it and list fields in `props`.

**min/max coding trap**

- Start `min` and `max` from `list.first` (not 0), handle an empty list. Always sanity-check output against input.
- Record return: `(int, int) minMax(...)`, destructure with `final (lo, hi) = ...`.

**Sealed + switch**

- Adding a subtype without updating the `switch` is a **compile error** ("not exhaustively matched"). That's the benefit.

**Bloc not updating**

- Mutating `state.items` and re-emitting gives the same list instance, so with Equatable the states are equal and `emit` is ignored. Fix: `[...state.items, newItem]` and include the list in `props`. Opposite bug: no `==`, so the UI rebuilds constantly.

**Collections use cases**

- List: ordered items shown in a `ListView`. Set: selected IDs, fast membership, no duplicates (needs `==`/`hashCode`). Map: lookup by key, e.g. `Map<int, User>`.
- `final` = variable fixed, list mutable. `const` = compile-time immutable. `List.unmodifiable` = unmodifiable **copy**.
- Shallow copy: new collection, same inner objects. Changing a nested object through the copy changes the original. Fix: immutable objects and new instances.
