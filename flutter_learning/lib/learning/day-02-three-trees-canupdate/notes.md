# Day 2: How Flutter updates the UI (three trees, State, keys, BuildContext)

## 60-second recap

Flutter doesn't edit the old UI. On every change you describe the whole UI again, and Flutter finds what's different. Three core trees make that cheap. **Widgets** are immutable descriptions, recreated on every build. **Elements** are the long-lived instances: each remembers its widget, parent, and (for stateful widgets) the State, and on every rebuild compares the new widget with the old one by **type and key** (`canUpdate`). Same means reuse (State kept, render object updated only if a property changed), different means replace (State disposed). **RenderObjects** do the expensive work (layout, painting, hit testing) and are adjusted, not rebuilt. Keys change the matching from position and type to identity, which matters for stateful items in lists that reorder or delete. `BuildContext` is the Element, and `of(context)` lookups go upward from it.

## Your analogy (restaurant)

- Widget = the order slip (paper, cheap, thrown away).
- Element = the head waiter for the table: compares each new slip with the old one, passes on only what changed, keeps a notebook (State).
- RenderObject = the kitchen (expensive, never rebuilt for each order, only told what to adjust).
- Key = the table number, so notebooks follow the table when tables are shuffled.

## Quick revision

| Concept               | One line                                                | Why it matters                                      |
| --------------------- | ------------------------------------------------------- | --------------------------------------------------- |
| Widget                | Immutable description, recreated every build            | Cheap, safe to share (`const`)                      |
| Element               | Live instance: holds widget, parent, State              | Does the diffing and owns the lifecycle             |
| RenderObject          | Layout, painting, hit testing                           | Expensive, so it's reused                           |
| Why three             | Each changes at a different speed                       | Cheap description, stable manager, expensive worker |
| `canUpdate`           | Same `runtimeType` AND same `key`                       | Decides reuse vs replace                            |
| State survival        | State lives in the element, the element is reused       | `didUpdateWidget` runs, `initState` doesn't         |
| State lost            | Type changes, key changes, or widget removed            | Know all three                                      |
| Keys                  | Match by identity instead of position and type          | Needed for stateful items in changing lists         |
| `BuildContext`        | It is the Element; lookups go upward                    | Explains the `Scaffold.of` bug                      |
| Context after `await` | Widget may be gone; check `mounted` / `context.mounted` | Common real-world crash                             |
| Lookup speed          | Each element keeps a map of inherited widgets above it  | `of(context)` is not a tree walk                    |

## Keys

| Key              | What it's for                                               |
| ---------------- | ----------------------------------------------------------- |
| `ValueKey`       | Match by a value, like an id (most common)                  |
| `ObjectKey`      | Match by an object's identity                               |
| `UniqueKey`      | Always new, forces a fresh state                            |
| `GlobalKey`      | Reach a widget's state from anywhere (heavy, use sparingly) |
| `PageStorageKey` | Remember scroll position                                    |

Mistakes to avoid: using the list **index** as the key, and creating a `UniqueKey()` inside `build`.

## Traps and corrections

- **There are more than three trees.** The widget, element, and render trees are the three your code drives, but Flutter also has a **layer tree** (compositing) and a **semantics tree** (accessibility). Don't claim "no more trees exist."
- Lead each answer with the answer in its first sentence. Interviewers decide quickly whether you know it.
- Context after `await`: finish with the exact check, `if (!mounted) return;` in a State, or `context.mounted` anywhere. You can also grab the `Navigator` or `ScaffoldMessenger` before the `await`.
- Optional nuance: `context.read` doesn't register a dependency, while `context.watch` does (provider). Newer Flutter also has `MediaQuery.sizeOf(context)`, which rebuilds only when the size changes.
- Written answers are longer than spoken ones. Practice the short versions below out loud.

## Experiment to run

Run the swap demo from `task.dart` and write down the **actual** output for each case: no keys (expect B: 3), with ValueKeys (expect B: 0), and a `SizedBox` in the else-branch (expect A: 0 on return). If a result differs from what you predicted, find out why before moving on.

## Interview Q&A (say each in about 60 to 90 seconds)

**Q1. The three trees.** Flutter keeps three core trees. The widget tree is an immutable, cheap description of the UI, recreated on every build. The element tree holds the live instance of each widget. It's long-lived, remembers the widget, parent, and State, and on every rebuild compares the new widget with the old using type and key to decide whether to reuse or replace. The render object tree does the expensive work, layout, painting, and hit testing, and is updated rather than rebuilt. Three, because each changes at a different speed: descriptions change constantly, expensive objects shouldn't. (There's also a layer tree and a semantics tree, but those three are what your code drives.)

**Q2. When is an element reused?** Flutter checks `canUpdate`: same `runtimeType` and same `key`. If both match, the element is reused and updated with the new widget, the State is kept, and the render object is only updated if a property changed. Otherwise the old element is discarded and a new one created. Keys change this matching from position and type to identity.

**Q3. Why does State survive?** State lives in the `StatefulElement`, not the widget. On rebuild a new widget is created, `canUpdate` passes, and the element is reused: its State gets the new widget, `didUpdateWidget` runs, and `build` runs again on the same State. `initState` isn't called again. If the type or key changes, or the widget is removed, the element is replaced and the State is disposed.

**Q4. The list bug.** The rows are stateful with no keys, so Flutter matches by position and type. The checked flag lives in each row's State, owned by the element at that position. When the first item is deleted, the first element is reused for the second item's data and keeps its State, and the last element is removed. The State doesn't move with the data, so the check lands on the wrong row. The fix is a stable unique key like `ValueKey(item.id)`, not the index.

**Q5. Toggling two counters.** It shows `B: 3`. Same type, same position, null keys, so `canUpdate` is true: the element and State are reused. The label comes from the widget, so it changes, and the count comes from State, so it stays. With ValueKeys it shows `B: 0` because the keys differ. With a `SizedBox` in the other branch, it resets to `A: 0` when it comes back.

**Q6. The Scaffold.of bug.** `Scaffold.of` searches upward from the context. The context in a `build` belongs to the widget being built, which sits above the Scaffold it returns, so no ancestor Scaffold is found and it throws. Fix it with a `Builder`, or move the button into its own widget so its context is below the Scaffold.

**Q7. What is BuildContext?** A handle to a widget's location in the tree. The object is the Element. Lookups like `Theme.of`, `MediaQuery.of`, and `Navigator.of` start there and go upward through ancestors, and reading an inherited widget registers the element as a dependent so it rebuilds when the data changes.

**Q8. Can you avoid context?** Yes, with a `GlobalKey` (like `navigatorKey`) or a service locator like GetIt. You give up scoping and automatic rebuilds. Use globals for app-wide singletons and context for scoped, reactive state.

**Q9. Context after an await.** After an `await` the widget may be gone, so its context belongs to an unmounted element, and using it throws ("looking up a deactivated widget's ancestor is unsafe"). Check `mounted` (or `context.mounted`) before using it, or grab the navigator or messenger before the `await`.

**Q10. How does the lookup work?** It's built on `InheritedWidget`. Each element keeps a map of the inherited widgets above it, keyed by type, so the lookup is constant time, not a tree walk. `of(context)` uses `dependOnInheritedWidgetOfExactType`, which registers the element. When the inherited widget updates and `updateShouldNotify` returns true, only the dependents rebuild.

## Recall plan (out loud, cover the page)

Tomorrow, in 3 days, in a week:

1. Widget vs Element vs RenderObject: what, lifetime, cost?
2. What does Flutter check to reuse an element?
3. Why does State survive, and when is it lost?
4. Why does a list without keys misplace State?
5. Why does `Scaffold.of(context)` fail in the same build?
6. Why is using context after an `await` a bug, and what is the fix?
7. (Day 1) Why does Flutter draw its own pixels, and what are the three layers?
