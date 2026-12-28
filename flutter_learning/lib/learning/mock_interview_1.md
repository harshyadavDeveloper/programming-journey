# Mock Interview 1 (Days 1 to 8)

## Scores (out of 5, strict, against an interview-ready answer)

| #   | Topic                                                          | Score | Main gap                                                                             |
| --- | -------------------------------------------------------------- | ----- | ------------------------------------------------------------------------------------ |
| 1   | How Flutter renders vs React Native                            | 4     | Missed the third cost: re-implementing platform look and accessibility               |
| 2   | Why rebuilding widgets isn't slow                              | 4     | Led with context, not the answer. Didn't state what each outcome of `canUpdate` does |
| 3   | Where to start the API call, create and dispose the controller | 4     | Thin "why": `initState` runs once. Cleanup too vague. Error wording                  |
| 4   | The list bug and keys                                          | 4     | Missing the mechanism: State lives in the element, matched by position and type      |
| 5   | Is `const` everywhere right?                                   | 3.5   | Didn't say when `const` doesn't help (parent never rebuilds, widget is dirty itself) |
| 6   | ListView in a Column                                           | 4.5   | Best answer. Tie it to "constraints go down"                                         |
| 7   | FutureBuilder restarting                                       | 4     | Said `didDependenciesUpdate`: the method is `didUpdateWidget`                        |
| 8   | go vs push, and a deep link for a logged-out user              | 4     | The go_router mechanism: `redirect`, `from` query parameter, `refreshListenable`     |
| 9   | From setState to pixels                                        | 2.5   | Blank on layout, paint, composite, raster and their threads                          |
| 10  | watch vs read                                                  | 5     | Complete and accurate                                                                |

**Overall: 3.95 out of 5.** Content is solid. The gaps are almost all in _delivery_, not knowledge.

## Patterns to fix

1. **Lead with the answer.** Your first sentence should be the answer, then the explanation.
2. **Go one layer deeper in the first answer.** Several first answers (Q3, Q4, Q5) stopped at the rule, and the follow-up lifted them by adding the mechanism. Put the mechanism in the first answer.
3. **Give both halves of a tradeoff.** Costs as well as advantages (Q1), when a tool doesn't help as well as when it does (Q5).
4. **Mix-ups under pressure.** `didUpdateWidget` (new config from the parent) vs `didChangeDependencies` (inherited data changed). The exact message is `setState() called after dispose()`.
5. **Recall the pipeline out loud.** You wrote it correctly on Day 4 but blanked in the mock.
6. **What went well:** asking for clarification, saying "I haven't done this in Flutter, but here's the logic" and giving the right logic, and stating the `shrinkWrap` cost unprompted.

## Review list

1. The pipeline in order, with threads: **build → layout → paint → composite → raster**, the first four on the UI thread and raster on the raster thread, within about 16 ms.
2. When `const` helps and when it doesn't.
3. The go_router login-then-deep-link flow.
4. `didUpdateWidget` vs `didChangeDependencies`.
5. The three costs of Flutter's approach.

## Model answers (say each in 60 to 90 seconds)

**Q1.** Flutter gets only an empty surface and touch events from the OS and draws every pixel itself, while React Native describes the UI and the OS draws its own native widgets. The gains are a consistent look on every device, no bridge to cross for UI operations, and full control of the rendering pipeline. The costs are a bigger app because the renderer ships inside it, re-implementing platform look and accessibility, and harder embedding of native views like maps and WebViews.

**Q2.** Because widgets are cheap, immutable descriptions, so recreating them is cheap, and the expensive elements and render objects are reused. For each widget Flutter checks `canUpdate`: same type and key means the element is reused, keeps its State, and the render object is updated only if a property changed. A different type or key means the old element and State are disposed and a new one is created.

**Q3.** I start the API call in `initState`, because it runs once, so the request isn't repeated on every rebuild (`build` runs many times). `initState` can't be async, so I start the call without awaiting it. I create the `TextEditingController` once as a State field, and in `dispose` I call `controller.dispose()` and cancel any subscriptions or timers, then `super.dispose()` last, so nothing leaks or fires after the screen is gone. If the response arrives after the user left, I check `mounted` before `setState`, and I cancel the request where I can.

**Q4.** The checkmark lives in each row's State, which lives in the element at that position. Without keys, Flutter matches old elements to new widgets by position and type, so after the first item is deleted, the element that held the ticked State is matched to a different item and the tick lands on the wrong row. The fix is a stable unique key like `ValueKey(item.id)`, not the index, which is tied to position and reproduces the bug. Keys aren't needed for stateless rows or lists that never reorder or delete.

**Q5.** Partly. `const` lets Flutter reuse the same instance, so when a parent rebuilds it skips that widget's whole subtree with no `build` and no diffing. But it only helps when a parent actually rebuilds, it only applies when constructor arguments are compile-time constants, and it doesn't skip a widget that is itself dirty (its own `setState`, or a changed inherited dependency). So I use it wherever it's free, but it isn't a blanket speedup.

**Q6.** The Column gives its children unbounded height, but a ListView needs a bounded height for its viewport. This is "constraints go down" in action. Fixes: wrap the ListView in `Expanded`, give it a fixed height with a `SizedBox`, or use `shrinkWrap: true`, which is costly for long lists. If the header should scroll with the list, use one ListView with the header as its first item, or a CustomScrollView with slivers.

**Q7.** The Future is created inside `build`, so every parent rebuild creates a new Future object. `FutureBuilder`'s State compares the old and new Future in `didUpdateWidget`, sees a different object, unsubscribes, resets to waiting, and subscribes again, which is why the spinner flashes and the API is called again. The fix is to create the Future once in `initState`, store it in a field, and pass that same field to `FutureBuilder`. To refresh on purpose, assign a new Future inside `setState`.

**Q8.** After login I use `context.go('/')`, because `go` rebuilds the stack to match the location, so the login screen isn't in the back stack. From the product list I use `context.push`, because it adds the product screen on top, so back returns to the list, and `push` also returns a Future with a result. For a logged-out user opening `https://shop.com/product/42`, the router's `redirect` runs before any screen is built, sees the user is logged out, and returns `/login?from=/product/42`. After login, the login screen calls `context.go(from ?? '/')`. `refreshListenable` re-runs `redirect` when auth state changes, and `redirect` returns `null` when already on `/login` to avoid a loop.

**Q9.** `setState` runs the callback synchronously, marks the element dirty, and schedules a frame. At the next frame, the dirty elements rebuild (build), then layout runs (constraints down, sizes up, parent sets position), then paint (render objects record drawing commands), then composite (layers assembled into a scene), and finally raster (the engine turns the scene into GPU work and pixels). Build, layout, paint, and composite run on the UI thread, and raster runs on the raster thread, all within about 16 ms.

**Q10.** `context.watch` reads the provider and subscribes, so the widget rebuilds when it changes, and it belongs inside `build`. `context.read` reads the value once without subscribing, so I use it in callbacks and `initState`. Using `watch` inside `onPressed` throws an assertion error, because it tries to listen from outside the build phase, and listening makes no sense there anyway.

## Recall plan (out loud, cover the page)

1. The pipeline phases in order, with threads.
2. When does `const` help, and when not?
3. `go` vs `push`, and the login-then-deep-link flow.
4. `didUpdateWidget` vs `didChangeDependencies`.
5. The three costs of drawing everything yourself.
