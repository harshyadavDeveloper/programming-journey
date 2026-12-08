# Day 2: The three trees and canUpdate

## 60-second recap

Flutter is declarative: you describe the UI for the current data, and the framework works out what changed. It keeps three trees. **Widgets** are immutable, cheap descriptions recreated on every build. **Elements** are the long-lived instances: each holds its widget, parent, and (for stateful widgets) the `State`, and manages mount, update, and unmount. **RenderObjects** are long-lived and expensive: they do layout and paint. On the first build each widget is inflated into an Element, and render widgets also create a RenderObject. On a rebuild, `updateChild` decides per child whether to remove it, keep it as is (identical instance), update it (`canUpdate` is true: same `runtimeType` and same `key`), or replace it with a new Element. State survives because it lives in the Element, and the Element is reused. Keys change the matching from position and type to identity, which matters for stateful children whose order or membership changes. `BuildContext` is the Element, and `of(context)` searches upward from that position.

## The analogy (house, extended)

- **Widget** = a blueprint page (paper, reprinted any time).
- **Element** = the site manager for one plot: holds the current blueprint and keeps a **notebook** (the `State`).
- **RenderObject** = the actual building (expensive, adjusted instead of demolished).
- New blueprint, same kind of building: adjust it, keep the notebook. Different kind: demolish, build new, notebook thrown away.
- **Key** = the flat number on each plan. Without it, managers are matched to plans by position, so when flat 1 is removed, manager 1's notes about tenant 1 get attached to flat 2.

## Quick revision

| Concept              | One line                                                                                                                                                 | Why it matters                                             |
| -------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------- |
| Widget               | Immutable description (final fields + optional key), recreated every build                                                                               | Cheap to recreate, safe to share (`const`)                 |
| Why immutable        | To compare old and new, they must be different objects                                                                                                   | A mutated-in-place widget leaves nothing to diff           |
| Element              | Long-lived instance: holds widget, parent, depth, slot, State, inherited map                                                                             | The glue and the lifecycle owner                           |
| RenderObject         | Long-lived, expensive: layout and paint                                                                                                                  | Only touched when a property really changed                |
| Why three trees      | Describing is cheap, comparing is cheap, expensive work happens only on real change                                                                      | The core of "how Flutter works internally"                 |
| Tree shapes differ   | Composing widgets (Stateless/Stateful, Container, Text) have Elements but no RenderObject                                                                | The RenderObject tree is smaller                           |
| `canUpdate`          | Same `runtimeType` AND same `key`                                                                                                                        | Decides reuse vs replace                                   |
| Reuse per Element    | Stateless: new widget + `build()`. Stateful: new widget, `state.widget` updated, `didUpdateWidget`, `build()`. RenderObjectElement: `updateRenderObject` | Explains why `widget` in State is always the latest        |
| RenderObject setters | Compare old and new value; do nothing if equal, else `markNeedsLayout`                                                                                   | Why rebuilding widgets is cheap                            |
| State survival       | Created once by the StatefulElement; Element reused, so State kept                                                                                       | Classic interview question                                 |
| State lost           | Type changes at that position, key changes, or widget removed                                                                                            | Know all three                                             |
| Keys                 | Match by identity instead of position and type                                                                                                           | Needed for stateful children when order/membership changes |
| BuildContext         | It is the Element; `of(context)` searches upward from it                                                                                                 | Explains the `Scaffold.of` bug                             |

## The four outcomes of updateChild

1. New widget is null: remove the old child.
2. New widget is the exact same instance: keep the child as is (why `const` helps, Day 3).
3. `canUpdate` is true: reuse the Element and update it with the new widget.
4. Otherwise: discard the old Element and inflate the new widget into a new Element.

```dart
static bool canUpdate(Widget oldWidget, Widget newWidget) {
  return oldWidget.runtimeType == newWidget.runtimeType
      && oldWidget.key == newWidget.key;
}
```

## State survival, step by step

1. `StatefulWidget.createElement()` makes a `StatefulElement`.
2. Its constructor calls `createState()` once and stores the State.
3. Each rebuild, the parent creates a new widget object.
4. `canUpdate` is true, so the Element (and its State) is reused.
5. The Element points `state.widget` at the new widget and calls `didUpdateWidget`.

## The list bug, traced

Old rows `[R1, R2 (ticked), R3]`, new list `[R2, R3]`.

- **No keys:** matched from the top by position and type. R1's State now gets R2's data, R2's (ticked) State gets R3's data, the third Element is dropped. The tick shows on R3.
- **ValueKey(id):** the top scan stops (key 1 ≠ key 2), so matching is by key. R2's Element keeps R2, R3's keeps R3, only R1's Element is removed. The tick stays on R2.
- Keys aren't needed for stateless children or lists that never reorder or remove items.

## Traps and corrections (from your rough recall)

- Say what `canUpdate` checks: **`runtimeType` and `key`**. Your recall named the function but not its rule.
- Keys do not make widgets "unique" everywhere. A key is unique among siblings (a `GlobalKey` is unique app-wide), and its job is to make matching use identity instead of position and type.
- "The Element connects the widget to the UI" is vague. Better: it is the persistent instance and the glue between widget and RenderObject, and it owns the lifecycle (mount, update, unmount), the State, and parent links.
- Not every Element has a RenderObject. Only render widgets create one, so the RenderObject tree is smaller.
- `of(context)` searches **upward** from the context's own position, so a context from the widget that creates a `Scaffold` can't find that Scaffold. Fix with a `Builder` or a separate widget.
- Your recall skipped "same instance: keep as is" and _why_ a list without keys misplaces State. Both are likely cross-questions.

## Experiments to run

1. Run the `Greeting` code with `debugDumpApp()` and `debugDumpRenderTree()` and compare with your Q2 trees.
2. Run the swap demo in Q6 with and without keys, then with a `SizedBox` in the else-branch.

## Interview Q&A

(Added after you answer Q1 to Q7 in `task.dart`.)

## Recall plan (out loud, cover the page)

Tomorrow, in 3 days, in a week:

1. Widget vs Element vs RenderObject: what, lifetime, cost?
2. What are the four outcomes of `updateChild`?
3. Why does State survive a rebuild, and when is it lost?
4. Why does a list without keys misplace State?
5. Why can't `Scaffold.of(context)` find a Scaffold created in the same build method?
