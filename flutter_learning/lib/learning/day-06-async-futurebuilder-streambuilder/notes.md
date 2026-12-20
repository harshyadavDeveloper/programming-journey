# Day 6: Async in Flutter (FutureBuilder, StreamBuilder, isolates, context after await)

## 60-second recap

`build()` must return a widget immediately, but data arrives later, so the UI needs loading, data, and error states. You can wire that yourself (`initState` + `setState`, with a `mounted` check) or use `FutureBuilder` (one value, later) and `StreamBuilder` (many values over time). Both are `StatefulWidget`s that subscribe in `initState`, keep an `AsyncSnapshot`, call `setState` on updates, and in `didUpdateWidget` resubscribe if the future or stream object changed. So the Future or Stream must be created **once**, not in `build`, or every rebuild restarts it. `await` only frees the isolate while waiting on I/O, so CPU-heavy work still blocks the UI thread: run it in another isolate with `compute` or `Isolate.run`. After any `await`, check `mounted` / `context.mounted` before using the context.

## Quick revision

| Concept                    | One line                                                                                                             | Why it matters                                           |
| -------------------------- | -------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------- |
| `AsyncSnapshot`            | `connectionState`, `hasData` / `data`, `hasError` / `error`                                                          | What the builder reads                                   |
| Future states              | `waiting` then `done`                                                                                                | Never `active`                                           |
| Stream states              | `none` (no stream), `waiting`, `active` (each event), `done`                                                         | `done` keeps the last data                               |
| Builder checks             | Check `waiting`, then `hasError`, then use `data`                                                                    | Avoids null and error crashes                            |
| Future in `build`          | New object each rebuild, `didUpdateWidget` sees a change and resubscribes                                            | Refetch on every rebuild, spinner flicker, possible loop |
| The fix                    | Create it once in `initState` (store in a field); to refresh, assign a new one in `setState`                         |                                                          |
| Single-subscription stream | Only one listener allowed                                                                                            | Second listen throws "already been listened to"          |
| Broadcast stream           | Many listeners                                                                                                       |                                                          |
| Which approach             | Builders for simple local display, `initState` + `setState` for control, state management for shared or complex data | Common tradeoff question                                 |
| `await` vs CPU work        | `await` doesn't move synchronous work off the UI thread                                                              | Heavy parsing causes jank                                |
| `compute` / `Isolate.run`  | Run a function in a new isolate, get a Future back                                                                   | `compute` needs a top-level or static function           |
| Isolate limits             | No shared memory (data copied), can't touch the UI, startup cost                                                     | Don't use for tiny work                                  |
| After an `await`           | Check `mounted` (State) or `context.mounted`                                                                         | Prevents using a dead context                            |

## Traps and corrections

- **Step 0 was skipped.** Those five recall questions from Days 2 to 4 are the spaced-repetition part, so answer them now, one line each, from memory.
- **Q2:** you gave the right fix, but add the mechanism: `FutureBuilder`'s State compares `oldWidget.future` with `widget.future` in `didUpdateWidget`, and a different object means it resubscribes and shows loading again. Also mention how to refresh deliberately: assign a new Future inside `setState`.
- **Q6:** your answer is accurate. A precise detail to add: if a stream is passed from the start, the first snapshot the builder sees is already `waiting`, because it subscribes in `initState`. `none` shows up only when the stream is null. After `done`, `snapshot.data` still holds the last value.
- **Q6 (bonus):** a StreamBuilder may not rebuild for every single event. Events that arrive within the same frame are batched, so the builder sees the latest snapshot. Use it to _display_ the latest value, not to process every event.
- **Q5:** add that `compute` needs a top-level or static function, and its arguments and result are copied between isolates.
- **Q7:** you can also capture the `Navigator` (or `ScaffoldMessenger`) **before** the `await`. The lint `use_build_context_synchronously` catches this mistake.
- Async Dart is not multithreading. It's one thread with an event loop, and only isolates give real parallelism.

## Experiments to run

1. Put `FutureBuilder(future: fetch(), ...)` in `build` with a `print` inside `fetch`, plus a parent that calls `setState` every second. Watch the repeated calls, then fix it by storing the Future in `initState`.
2. Parse a large JSON string on the UI thread, then with `compute`, and watch the performance overlay in profile mode.
3. Use `StreamBuilder` with `Stream.periodic` and print `connectionState` in the builder to see the states.

## Interview Q&A (say each in about 60 to 90 seconds)

**Q1. FutureBuilder.** It's a StatefulWidget that builds UI from a Future. Internally it keeps an `AsyncSnapshot` describing the Future's state. In the builder I check `connectionState` for waiting, `hasError` for errors, and then use `data`, showing a loading indicator, an error message, or the real UI. I never create the Future in `build`. I create it once in `initState` and pass it in.

**Q2. Don't create the Future in build.** `build` runs many times, and each run would create a new Future. `FutureBuilder` compares the old and new Future in `didUpdateWidget`, so a new object makes it resubscribe and restart, which means repeated API calls and a flickering spinner. The fix is to create and store the Future once in `initState` and pass the stored one in. To refresh on purpose, assign a new Future inside `setState`.

**Q3. FutureBuilder vs StreamBuilder.** `FutureBuilder` is for a single result later, like fetching user details. `StreamBuilder` is for many values over time, like chat messages or sensor data. Both rebuild from the latest `AsyncSnapshot`. A single-subscription stream allows one listener, while a broadcast stream allows many.

**Q4. Which approach when.** For a simple call whose result is only used in one widget, `FutureBuilder`. When I need control, like retries, pull-to-refresh, or combining calls, `initState` with `setState`. When data is shared across screens, cached, or the logic should be testable, a state management solution. I wouldn't add that extra complexity for a simple case.

**Q5. await and heavy work.** `await` only waits for an asynchronous operation. It doesn't move synchronous CPU work off the UI isolate, so parsing a huge JSON file still blocks it and causes jank. For one-off heavy tasks I use `compute` or `Isolate.run`, and `Isolate.spawn` for long-lived workers. Isolates cost startup time, don't share memory (data is copied), and can't touch the UI, so I use them only for genuinely heavy work.

**Q6. StreamBuilder states.** With a stream provided it starts in `waiting`, moves to `active` on each event, and ends in `done` when the stream closes. `none` appears only when there's no stream, and after `done` the last data is still available.

**Q7. Context after an await.** The widget may be gone by the time the `await` finishes, so the context belongs to an unmounted widget and using it throws. I check `context.mounted` (or `mounted` in a State) after the `await`, or capture the Navigator before it.

## Recall plan (out loud, cover the page)

Tomorrow, in 3 days, in a week:

1. What does `FutureBuilder` do inside, and why not create the Future in `build`?
2. Future vs Stream: which builder for which, and the connection states?
3. Why `await` doesn't fix heavy computation, and what does.
4. The fix for context after an `await`.
5. (Day 5) Why does a ListView in a Column fail, and what are the fixes?
