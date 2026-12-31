# Day 8: State management

## 60-second recap

Flutter is declarative, so the UI is a function of state. **Ephemeral state** lives in one widget (`setState`), and **app state** is shared across widgets or screens and lives above them. Lifting state up works until the widgets are far apart, and then you get prop drilling. State management makes shared state available to any widget below a point in the tree and rebuilds only the dependents. The foundation is `InheritedWidget`: `of(context)` finds it through a type-keyed map and registers a dependency, and when `updateShouldNotify` returns true only dependents rebuild. It's immutable, so it needs boilerplate to change, which is why Provider wraps it: a `ChangeNotifier` holds state and calls `notifyListeners()`, `ChangeNotifierProvider` puts it in the tree, `context.watch` rebuilds (in `build`), `context.read` doesn't (in callbacks), and `context.select` rebuilds only when one value changes. Provider is simple, Riverpod is context-free and compile-time safe, and Bloc is event → state and highly predictable but heavier.

## Quick revision

| Concept                  | One line                                                                       | Why it matters                            |
| ------------------------ | ------------------------------------------------------------------------------ | ----------------------------------------- |
| Ephemeral state          | Used by one widget (tab, text field, animation)                                | `setState` is enough                      |
| App state                | Shared across widgets or screens (user, cart, theme)                           | Must live above its users                 |
| Lifting state up         | Move state to the nearest common ancestor, data down, events up                | Single source of truth                    |
| Prop drilling            | Passing data through widgets that don't use it                                 | The problem state management solves       |
| `InheritedWidget`        | Shares data down the tree, `of(context)` registers a dependency                | Foundation of Provider, Theme, MediaQuery |
| `updateShouldNotify`     | Decides whether dependents rebuild                                             | Controls rebuilds                         |
| `ChangeNotifier`         | Holds state, calls `notifyListeners()`                                         | Forgetting the call leaves the UI stale   |
| `ChangeNotifierProvider` | Puts it in the tree, creates once, disposes it                                 | Create in `create:`, not in `build`       |
| `context.watch`          | Subscribe and rebuild                                                          | Only inside `build`                       |
| `context.read`           | Get it without subscribing                                                     | Callbacks and `initState`                 |
| `context.select`         | Rebuild only when the selected value changes                                   | Select simple values like `.length`       |
| `Consumer` / `Selector`  | Widget form of watch / select, limits the rebuild to the builder               | Place low in the tree                     |
| Riverpod                 | From Provider's author, global providers read through `ref`, no `BuildContext` | Compile-time safe, easy tests, good async |
| Bloc / Cubit             | Event → state, Cubit uses `emit`                                               | Predictable, traceable, heavier           |

## Traps and corrections

- **Q5 is now answered**, and it's solid: one strength and one cost of each, a clear way to choose, and real experience as evidence. Be ready for cross-questions on your Bloc claim (see below).
- **Q2:** you wrote that with a plain `InheritedWidget` "every dependent rebuilds on any change." More precisely, dependents rebuild whenever `updateShouldNotify` returns true. You control that, but you can't listen to individual fields (`InheritedModel` exists for that).
- **Q3:** good detail that `select` compares with `==`, which is why you select simple values.
- Never create a `ChangeNotifier` inside `build`, and never call `notifyListeners` while the tree is building.
- Give reasoning, not loyalty, when asked to choose between libraries.
- **Prepare for follow-ups on your own projects.** When you say you used Bloc with Clean Architecture on Salcete Pharma, expect: why Bloc and not Cubit, what goes in each layer, how you tested it, what went wrong, what you'd change. For Bizzmirth (Provider), expect: why Provider, and what you'd choose today. Have two or three specific details ready for each project (see the Day 10 notes).
- Small additions: Provider's `ChangeNotifier` is mutable, which is easier to misuse at scale, Riverpod providers auto-dispose when unused, and Bloc uses `BlocBuilder` for UI and `BlocListener` for side effects.

## Experiments to run

1. Build a small counter with `ChangeNotifierProvider`. Put a `print` in two widgets, one using `watch` and one using `select` on a different field, and confirm only the right one rebuilds.
2. Swap `context.read` into `build` and confirm the UI goes stale. Then put `context.watch` into `onPressed` and read the assertion message.
3. Move a `Consumer` from the top of a screen to a single leaf widget and compare which widgets rebuild.

## Interview Q&A (say each in about 60 to 90 seconds)

**Q1. Why state management.** Flutter is declarative, so UI is a function of state, and when state changes the dependent widgets rebuild. Ephemeral state is local to one widget, like the selected tab or a text field, and `setState` is right for it. App state is shared across widgets or screens, like the user, the cart, or the theme. I can lift state to the nearest common ancestor and pass it down, but when widgets are far apart that becomes prop drilling. State management makes shared state available to any widget below a point in the tree, rebuilds only the dependents, and separates logic from UI so it's testable.

**Q2. InheritedWidget.** An `InheritedWidget` sits high in the tree and shares data with its descendants. `of(context)` calls `dependOnInheritedWidgetOfExactType`, which finds the nearest ancestor of that type through a type-keyed map each element keeps, and registers the caller as a dependent. When the widget is replaced with new data, `updateShouldNotify` decides whether to notify, and if so only the dependents rebuild. `Theme.of` and `MediaQuery.of` work this way. It's rarely used directly because a widget is immutable, so you need a StatefulWidget above it to hold and change the state, plus boilerplate and no built-in disposal. Provider wraps it.

**Q3. How Provider works.** A `ChangeNotifier` holds state and calls `notifyListeners()` when it changes. `ChangeNotifierProvider` places it in the tree with an inherited widget underneath, creates it once, and disposes it. `context.watch<T>()` subscribes and rebuilds on every notification, so it belongs in `build`. `context.read<T>()` gets the notifier without subscribing, so I use it in callbacks and `initState`. `context.select` subscribes but rebuilds only when the selected value changes, compared with `==`, so I select simple values. Two gotchas: forgetting `notifyListeners()` leaves the UI stale, and using `read` in `build` means the widget never updates.

**Q4. Consumer and rebuild scope.** `Consumer` is the widget form of `watch`: it rebuilds only its own builder when the notifier changes. A `watch` high in `build` rebuilds the whole widget. To limit rebuilds I place the `Consumer` as low as possible, use its `child` parameter for expensive parts that don't depend on the data, use `Selector` or `context.select` so only a specific value triggers a rebuild, and use `const` widgets, which Flutter skips because they're the identical instance.

**Q5. Provider vs Riverpod vs Bloc.** All three expose state to the widget tree and rebuild only what depends on it. They differ in structure and safety. Provider wraps `InheritedWidget`, usually with `ChangeNotifier`: quick to learn and fine for small apps, but it depends on `BuildContext`, a missing provider is a runtime error, and nothing enforces how state changes. Riverpod, from Provider's author, declares providers globally in a container instead of the widget tree, so no context is needed, with compile-time safety, easy overrides in tests, and strong async support. The cost is a larger API. Bloc is the most structured: events (or Cubit methods) go in and states come out, one-way and predictable, very testable and good for big teams, but with more boilerplate. I choose by app size, team, and testing needs: small app or prototype, Provider or Cubit; mid-sized and async-heavy, Riverpod; large with many developers or heavy testing needs, Bloc. I've used Provider on the Bizzmirth app and Bloc with Clean Architecture on Salcete Pharma [say your real reason for choosing Bloc there], and I'd choose differently if the constraints changed. Consistency inside a codebase matters more than the tool.

**Q6. watch vs read bugs.** There are two bugs. `context.read` inside `build` doesn't subscribe, so the widget never rebuilds and the text stays stale. The fix is `context.watch`, or better `context.select((CounterModel c) => c.value)`. `context.watch` inside `onPressed` runs outside `build`, so Provider throws an assertion error. The fix is `context.read<CounterModel>().increment()`.

**Q7. Lifting state up.** It means moving state from individual widgets into their nearest common ancestor, so they share one source of truth. The parent passes the value down through constructors and passes callbacks down so children can ask it to change: data flows down, events flow up. The problem when widgets are far apart is prop drilling: the value and callbacks pass through many widgets that don't use them, which makes code brittle and hard to reuse and test, and the owner's `setState` can rebuild a large subtree. State management lets distant widgets read the state directly and rebuilds only the dependents.

## Bonus (to be added when you answer B1 to B3)

B1 Cubit vs Bloc, B2 Riverpod providers and `ref.watch` vs `ref.read`, B3 which state management you'd pick for a new app and how you'd justify it.

## Recall plan (out loud, cover the page)

Tomorrow, in 3 days, in a week:

1. Ephemeral state vs app state, and what `InheritedWidget` does.
2. `watch` vs `read` vs `select`.
3. Provider vs Riverpod vs Bloc: one strength of each.
4. (Day 7) `go` vs `push` in `go_router`.
5. (Day 6) Why not create the Future in `build`?
