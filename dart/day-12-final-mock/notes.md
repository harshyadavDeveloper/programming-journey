# Day 12: Final Mock Interview (Days 1 to 11)

Rules: answer without notes, 4 to 8 sentences, spoken style. Score out of 5.

---

Future<void> main() async {
print('A');
Future(() => print('B')).then((\_) => print('C'));
Future.microtask(() => print('D'));
scheduleMicrotask(() => print('E'));
await null;
print('F');
Future.delayed(Duration.zero, () => print('G'));
print('H');
}

## Q1. Predict the output (event loop, microtasks, await null, Future.then)

**My answer:** `A D E F H B C G` (correct), with full step-by-step reasoning.

**Score: 4.5/5**

**Fix:** `.then` on a **pending** Future runs **synchronously right after that Future completes** (same event, no microtask hop). That's why `C` follows `B` directly. `B` before `G` because events run in creation order.

**Tightened answer:**

> Synchronous code runs first, so `A` prints. Then all microtasks run in order: `D`, `E`, and the continuation after `await null`, which prints `F` and `H` and queues `G`. Then the events run in creation order: `B`, with its `.then` callback `C` running right after it in the same event, and then `G`.

---

## Q2. Spot the bug: forEach with an async callback

**My answer (summary):** `forEach` doesn't await the Future from its async callback, so "all saved" prints early. Errors aren't handled by the caller. Fix: `for-in` + `await` (sequential) or `Future.wait` + `map` (concurrent, independent saves). Both let errors propagate.

**Score: 4.5/5**

**Fixes:** the failed Futures become **unhandled async errors** (plain Dart: crash; Flutter: logged, app keeps running), not nothing. Show the code. `Future.wait` waits for all, then throws the first error. Mention batching.

**Tightened answer:**

> `forEach` ignores the Future returned by its async callback, so it starts all the saves, doesn't wait, and moves on, and `'all saved'` prints too early. The failed saves become unhandled async errors, so the user sees nothing while the console shows the error. To save in order I'd use a `for-in` loop with `await`. To save at the same time, if the saves are independent, I'd use `await Future.wait(items.map(repo.save))`. By default that waits for all of them and then throws the first error, so I'd catch it in the caller. I might also batch the saves so I don't flood the server.

---

## Q3. Two listeners on one stream; StreamBuilder restarting the counter

**My answer (summary):** Single-subscription stream listened to twice. Fix: broadcast (drawback: no buffer, old messages lost) or listen once in a shared parent and pass data down. Counter: stream created inside `build()` gives a new stream each rebuild. Fix: create it in `initState`.

**Score: 4.5/5**

**Missing:** best chat design (listen once in a controller/Bloc, keep messages in a list in state), `asBroadcastStream()` / `BehaviorSubject` (replays only the latest), symptom (new stream -> resubscribe -> `waiting`, restarts), `didUpdateWidget`, close controllers you own in `dispose()`.

**Tightened answer:**

> The first error happens because a plain `StreamController` makes a single-subscription stream, which allows only one listener. I could make it broadcast with `asBroadcastStream()`, but then nothing is buffered, so a widget that starts listening late misses earlier messages, which is a problem for a chat. A better design is to listen once in a controller or Bloc, keep the messages in a list in state, and let both widgets read that state. The counter problem is that I create the stream inside `build()`, so every parent rebuild gives `StreamBuilder` a brand-new stream and the counter restarts. I'd create the stream once in `initState`, or move it to the controller, and close any controller I own in `dispose()`.

---

## Q4. Compressing and uploading 20 photos: UI stutters, progress bar jumps

**My answer (summary):** Compression is CPU-bound, so move it to a background isolate (`compute`/`Isolate.run`). Upload is async I/O, no isolate needed. Consider isolate communication, memory, progress, errors, cancellation. Process in batches.

**Score: 4/5**

**Missing:** confirm in DevTools first; send file paths not big byte arrays (copy cost, `TransferableTypedData`); `Isolate.run` can't report progress mid-way (use per-image updates or a long-lived worker with ports); limit concurrency (don't spawn 20 isolates); overlap compress and upload; limits (no UI/`rootBundle`, plugins, `compute` on web = main thread); progress bar jumps because the UI thread is blocked.

**Tightened answer:**

> Compression is CPU-heavy, so doing it on the main isolate blocks frames, which explains the stutter and the jumpy progress bar. I'd confirm that in DevTools first, then move the compression to a background isolate with `Isolate.run`, or `compute`, passing file paths instead of big byte arrays so I don't copy large messages. The upload is network I/O, so normal `async` code is enough, and I can overlap uploading one image with compressing the next. I wouldn't spawn 20 isolates at once. I'd process the images one at a time or in a small batch to keep memory down. For progress, I'd update after each image completes, or use a long-lived worker that sends a message per image. I'd also handle errors per image, allow cancellation, and remember an isolate can't touch the UI or some plugins, and on web `compute` runs on the main thread.

---

## Q5. Review: `late User user` + `nickname!` crash; final vs const

**My answer (summary):** `nickname!` throws the null-check error when null. `late user` is read in `build` before the async `loadUser` finishes, so it throws. Compiler trusts `!` and `late` (promises), runtime checks them. Fix: nullable user, loader, `mounted` check, safe fallback. `final` = assigned once, object can stay mutable. `const` = compile-time immutable. Const widgets reuse canonical instances; they don't stop the parent rebuilding and don't guarantee the subtree never rebuilds.

**Score: 4.5/5**

**Fixes:** `nickname?.length ?? 0` shows "(0)", so use `nickname ?? 'no nickname'` or hide it. Add `try`/`catch`/`finally` (loader never stops on error). Const benefit: **identical instance, so Flutter can skip rebuilding that subtree** when the parent rebuilds; it can still rebuild if it depends on changed `Theme`/`MediaQuery` or has its own `setState`. Name the errors (`_TypeError: Null check operator...`, late-initialization error).

**Tightened answer:**

> There are two crashes. First, `nickname!` asserts a nullable value is non-null, so when it's null at runtime it throws the null-check error. Second, `late User user` promises to be set before it's read, but `loadUser` is async: `initState` starts it, the first `await` suspends it, and `build` runs before the user arrives, so reading `user` throws a late-initialization error. The compiler didn't catch either because `!` and `late` are my promises to it: it trusts them, and the check moves to runtime. I'd make `user` nullable, track loading and error state with `try`/`catch`/`finally`, show a loader until the data arrives, check `mounted` before `setState`, and show a fallback instead of using `!`. `final` fixes the variable but the object can still be mutable. `const` is a compile-time, immutable constant. Const widgets are created once and reused, so when a parent rebuilds, Flutter can skip rebuilding that subtree, although it still can if it depends on something that changed or has its own state.

---
