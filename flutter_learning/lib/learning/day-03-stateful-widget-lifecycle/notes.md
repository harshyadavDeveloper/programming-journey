# Day 3: The StatefulWidget lifecycle

## 60-second recap

A StatelessWidget has no memory: its UI depends only on its constructor values and inherited data, though it still rebuilds when its parent passes new data. A StatefulWidget keeps changing memory in a `State` object that survives rebuilds, because the widget is a throwaway blueprint and the State is the long-lived notebook. A State's life runs: `createState` → `initState` (one-time setup) → `didChangeDependencies` (setup that depends on inherited data, and again whenever that data changes) → `build`. While alive, `setState`, a new widget from the parent (`didUpdateWidget`), or an inherited-data change leads to `build`. At the end: `deactivate` → `dispose` (release everything you created). `setState` runs the callback, marks the element dirty, and schedules a rebuild. Hot reload keeps State and doesn't re-run `initState`, hot restart restarts from `main()` and resets State, and a full restart rebuilds native code.

## The lifecycle

```
BORN      createState → initState → didChangeDependencies → build

ALIVE     setState ─────────────────────────→ build
          parent gives new widget → didUpdateWidget → build
          inherited data changes → didChangeDependencies → build

REMOVED   deactivate → dispose
```

## Quick revision

| Concept                 | One line                                                                        | Why it matters                                                    |
| ----------------------- | ------------------------------------------------------------------------------- | ----------------------------------------------------------------- |
| Stateless               | No memory, rebuilds when the parent or inherited data changes                   | Default choice                                                    |
| Stateful                | Keeps changing memory in a State                                                | Use only for local, changing state                                |
| `initState`             | Once, before the first build: controllers, subscriptions, first request         | Call `super.initState()` first                                    |
| `didChangeDependencies` | After `initState`, and again whenever an inherited widget it depends on changes | Home for context-dependent setup; can run many times              |
| `build`                 | Runs many times, must be fast and pure                                          | No network calls, no `setState`                                   |
| `didUpdateWidget`       | Parent gave the same State a new widget                                         | Compare `oldWidget` with `widget`, react (e.g. refetch)           |
| `deactivate`            | Removed from the tree, maybe temporarily                                        | `GlobalKey` can reinsert it                                       |
| `dispose`               | Removed for good: cancel timers, subscriptions, dispose controllers             | Call `super.dispose()` last                                       |
| `setState`              | Runs callback now, marks dirty, schedules a rebuild                             | Not in `build`, not after `dispose`, callback must be synchronous |
| `mounted`               | True until `dispose`                                                            | Check after any `await` before `setState` or using context        |
| Hot reload              | Injects code, keeps State, `initState` not re-run                               | UI changes in `build`                                             |
| Hot restart             | Restarts from `main()`, resets all State                                        | Changes to `initState`, `main`, globals, statics                  |
| Full restart            | Rebuilds the native app                                                         | Native code, plugins, manifest files                              |

## Traps and corrections

- Q3: `Theme.of(context)` doesn't "walk up the tree." As in Day 2, each element keeps a map of the inherited widgets above it, so it's a lookup by type that also registers a dependency. That registration is what's forbidden in `initState`.
- Written answers are accurate but long. Lead with the answer and keep each one to 60 to 90 seconds (short versions below).
- `didChangeDependencies` can run many times. Never put one-time setup there without a guard flag.
- A StatelessWidget can still rebuild (new data from the parent, or a changed inherited dependency). It just can't trigger its own rebuild.
- For timers and streams, cancelling in `dispose` is the root fix. A `mounted` check is only a safety net.

## Experiment to run

Put the `Child` class from `task.dart` under a parent with two buttons: one increments `n`, one toggles whether `Child` is shown. Check the prints for (a) first appearance, (b) `n` changes, (c) removal. Then add a `deactivate` print and confirm it fires before `dispose`.

## Interview Q&A (say each in about 60 to 90 seconds)

**Q1. Stateless vs Stateful.** I use a StatelessWidget when the widget owns no mutable state: its UI depends only on its constructor values and inherited data like Theme. It can still rebuild when its parent passes new data, but it can't trigger its own rebuild. I use a StatefulWidget when it owns local state that changes over time and the UI must react, like a counter, a form field, or an animation. The widget is recreated often, but the State persists. I default to stateless, and once state has to be shared across screens I move it into a state management solution.

**Q2. The lifecycle in order.** `createState` runs once and returns the State. `initState` runs once, for one-time setup like controllers, subscriptions, and the first request. `didChangeDependencies` runs right after, and again whenever an inherited widget I depend on changes. `build` runs after those and on every `setState`, parent rebuild, or dependency change. `didUpdateWidget` runs when the parent gives the same State a new configuration, so I compare old and new and react. `deactivate` runs when it's removed from the tree, maybe temporarily. `dispose` runs when it's gone for good, and I release controllers, timers, and subscriptions there. After `dispose`, `mounted` is false.

**Q3. initState vs didChangeDependencies.** `initState` runs once, for setup that doesn't depend on inherited widgets. `didChangeDependencies` runs right after `initState` and again every time an inherited widget I depend on changes, like Theme or MediaQuery. `Theme.of(context)` fails in `initState` because it registers a dependency on the inherited widget, which Flutter forbids before `initState` finishes: `initState` runs only once, so it could never react to a later change. So context-dependent setup goes in `didChangeDependencies` or `build`, and one-time independent setup goes in `initState`.

**Q4. What setState does.** It runs the callback synchronously, so the variable changes. It marks the element dirty. It schedules a frame, and on that frame `build` runs again. If I change a variable without `setState`, the data changes but nothing marks the element dirty, so no rebuild happens and the screen stays stale. The callback must be synchronous, so I do async work first and call `setState` with just the assignment. I never call it inside `build`, and after any `await` I check `mounted`.

**Q5. Print order.** (a) `initState`, `didChangeDependencies`, `build`. (b) `didUpdateWidget`, `build`. The State is reused, so `initState` and `didChangeDependencies` don't run again. (c) `dispose` (`deactivate` runs first but isn't printed).

**Q6. The timer bug.** The `Timer.periodic` is never cancelled. After the user leaves, the State is disposed but the timer keeps firing, so the next tick calls `setState` on a disposed State and throws. It's also a leak, because the timer holds a reference to the State. The fix is to store the timer in a field and call `_timer?.cancel()` in `dispose`, before `super.dispose()`.

**Q7. Hot reload and initState.** Hot reload injects the new code into the running VM (JIT) and rebuilds the tree, but it keeps existing State, so `initState` doesn't run again. Use a hot restart, which restarts from `main()` and resets all State. A full restart rebuilds the native app and is needed after native code, plugin, or manifest changes.

**Bonus: why `super.initState()` first and `super.dispose()` last?** Calling super first in `initState` lets the framework finish its own setup before your code runs. Calling super last in `dispose` means your cleanup happens before the framework tears the State down.

## Recall plan (out loud, cover the page)

Tomorrow, in 3 days, in a week:

1. The lifecycle order, creation to removal.
2. `initState` vs `didChangeDependencies` vs `didUpdateWidget`.
3. What does `setState` do, and when must you not call it?
4. Hot reload vs hot restart vs full restart.
5. (Day 2) Why does State survive a rebuild, and when is it lost?
