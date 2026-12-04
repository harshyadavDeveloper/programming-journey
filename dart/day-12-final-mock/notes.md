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

## Q6. Design: Email/Sms/Push senders, retry + logging, fakes in tests

**My answer (summary):** Abstract `NotificationSender` with `send()`. Mixins for logging (all) and retry (email/SMS). Fakes with `implements` that record messages. Prefer composition: inject `Logger` and `RetryHandler`.

**Score: 4.5/5**

**Missing:** `abstract interface class` (Dart 3), why `implements` for the fake (must implement everything, inherits no real code; with mocktail: `class MockSender extends Mock implements NotificationSender {}`), honest mixin vs composition trade-off (mixin = quick but baked in, no constructor params; composition = configurable, easy to swap), retry details (await in try/catch loop, limit attempts, rethrow last error), idempotency/duplicate risk for SMS.

**Tightened answer:**

> I'd define an `abstract interface class NotificationSender` with a `send` method as the contract. `EmailSender`, `SmsSender` and `PushSender` implement it. For shared behavior, I could use mixins, a logging mixin for all of them and a retry mixin for email and SMS, which is quick and simple. For tests I'd write a fake that `implements` the interface and records messages, so it inherits none of the real code and nothing can hit the network. But I'd actually prefer composition for retry and logging: inject a `Logger` and a retry policy through the constructor, because mixins can't take constructor parameters and the behavior is baked in, while injected dependencies are configurable and easy to swap in tests. For the retry itself I'd loop with `await`, limit the attempts, and rethrow the last error. For SMS I'd be careful about duplicates, and use an idempotency key.

---

## Q7. Rapid-fire: Day 9 leftovers

**Score: 5/5**

1. **Getter/setter:** read/update properties with encapsulation. A setter (instead of a public field) allows validation or transformation, and lets me change storage later without changing callers. A getter can be computed.
2. **`static`:** belongs to the class, one copy shared by all instances, called via the class name. A static method can't use `this` (no instance).
3. **Redirecting constructor:** delegates to another constructor of the same class with `this(...)`, e.g. `Point.origin() : this(0, 0);`. Avoids duplicated initialization logic.
4. **Class modifiers (outside the declaring library):**
   - `interface class`: can implement, not extend.
   - `base class`: can extend (subclass must be `base`/`final`/`sealed`), not implement.
   - `final class`: neither extend nor implement.
   - `sealed class`: implicitly abstract, subtypes only in its own library, gives an exhaustive `switch`.
5. **`is` vs `as`:** `is` checks the type (and promotes the variable). `as` casts, throws `TypeError` if wrong. Mnemonic: _is checks, as casts._

---

## Q8. Two bugs: Bloc list not updating; Set duplicates + containsKey fails after edit

**My answer (summary):** Bug 1: mutating the list means old and new states share the same list, Equatable sees them equal, `emit` is ignored. Fix: new list + new state. Bug 2: Set/Map use `hashCode` and `==`; mutable fields change the hash after insertion; no equality override means identity equality. Prevent both with immutability, consistent value equality/hash, and not mutating key fields.

**Score: 4.5/5**

**Missing:** show the fix (`[...state.posts, newPost]`, include in `props`); opposite symptom (no `==`: constant rebuilds); duplicates cause #1 = only `==` overridden (different hashes); `containsKey` fails because the object sits in the bucket for its **old** hash; fix = `final` fields, replace via `copyWith`, or key by stable ID.

**Tightened answer:**

> In the first bug, I mutate the existing list and emit a state that holds that same list instance, so with Equatable the old and new states are equal and `emit` is ignored. I'd create a new list, `[...state.posts, newPost]`, include it in `props`, and emit a new state with `copyWith`. In the second bug, there are two problems. If `==` is overridden without `hashCode`, equal users get different hash codes and land in different buckets, so the Set keeps what look like duplicates. And if a field used in the hash is mutable, editing it after insertion leaves the user stored under its old hash, so `containsKey` misses it. I'd keep those fields `final`, replace a user with a `copyWith` copy instead of editing it, or key the map by a stable ID. The rule behind both is immutability with consistent value equality.

---

## Q9. Redesign a status-enum state with Dart 3 (sealed, switch, records, patterns)

**My answer (summary):** Sealed subclasses (`PostLoading`, `PostSuccess`, `PostFailure`), each with only its own data. Exhaustive `switch` in the UI, compiler flags a missing case later. Record = immutable bundle for multiple values, destructurable, built-in equality. Pattern matching checks type/structure and extracts values.

**Score: 3.5/5**

**Missing:** the code sketch (asked for it); why old design fails (type system allows `success` + `data == null`; sealed makes invalid states unrepresentable); concrete pattern examples; Equatable on states.

**Code (verified):**

```dart
sealed class PostState { const PostState(); }
class PostLoading extends PostState { const PostLoading(); }
class PostSuccess extends PostState { const PostSuccess(this.posts); final List<String> posts; }
class PostFailure extends PostState { const PostFailure(this.message); final String message; }

Widget build(PostState s) => switch (s) {
      PostLoading() => const CircularProgressIndicator(),
      PostSuccess(posts: []) => const Text('No posts'),
      PostSuccess(:final posts) => PostList(posts),
      PostFailure(:final message) => ErrorView(message),
    };
```

**Pattern examples (verified):** `final (lo, hi) = minMax([4, 9, 2]);` · `final [first, ...rest] = [1, 2, 3];` · `if (json case {'name': String name}) ...` · `PostSuccess(posts: [])`.

**Tightened answer:**

> With one class holding a status enum and nullable `data` and `error`, the type system allows impossible combinations, like success with no data. I'd redesign the state as a `sealed class` with subclasses `PostLoading`, `PostSuccess(posts)` and `PostFailure(message)`, so each carries exactly the data that state needs and the bad combinations can't be built. In the UI I'd use a `switch` expression over the state. Because it's sealed, the compiler checks that every case is handled, and adding a new state later produces a compile error until I handle it. A record is a lightweight, immutable group of values with built-in value equality, useful for returning several values, like `(min, max)`. Pattern matching checks a value's type or shape and extracts parts of it, for example `final (lo, hi) = minMax(list)`, or matching `PostSuccess(posts: [])` for an empty list.

---

## Q10. Teammate: debug jank, initState change ignored, hot reload after adding a native plugin

**My answer (summary):** JIT compiles at runtime (hot reload, faster dev loop); AOT compiles ahead of time (native code, production). Debug = JIT; profile/release = AOT. Debug jank isn't proof of slowness: measure on a physical device in profile mode with DevTools Performance. Hot reload keeps state and doesn't re-run `initState`: use hot restart. Native plugin: hot reload can't apply it: full restart.

**Score: 4.5/5**

**Missing:** concrete reasons debug is slow (JIT, assertions, debug hooks, not optimized) vs release (optimized native, no asserts, tree shaking); why hot reload can't (needs JIT; keeps the `State` object; native code is outside the Dart VM); friendly tone; `flutter pub get` then stop and run again.

**Tightened answer:**

> On the first point, debug mode isn't a fair test. It uses JIT, has assertions and debugging tools on, and isn't optimized for speed. In release, Dart is compiled ahead of time into optimized native code, so I'd measure in profile mode on a real device with DevTools' Performance view. That tells you where frames really drop. On the second, hot reload injects new code but keeps the existing `State` object, so `initState` doesn't run again. A hot restart re-runs `main()` and rebuilds the widget tree, so that picks up the change. On the third, hot reload only updates Dart code in the running VM, and a native plugin lives outside of it. After adding the plugin and running `pub get`, you need to stop the app and run it again so it's rebuilt with the native code.

---

## Q11 (bonus). Memory grows each time the screen opens/closes; leftover StreamSubscription and AnimationController

**My answer (summary):** GC frees what's unreachable; still-reachable objects aren't freed even if unused. Causes: uncancelled subscriptions, undisposed controllers, timers, listeners, static/global collections. Find with DevTools Memory (heap, retaining paths). Fix in `dispose()`.

**Score: 4.5/5**

**Missing:** why they stay alive (running streams/timers/controllers are referenced by the runtime; their callbacks capture the `State`); closures stored in a global/singleton; snapshot workflow (snapshot, open/close screen several times, force GC, snapshot, diff, follow the retaining path; check for newer leak detection in DevTools); generational GC in one line; `super.dispose()` last.

**Code (dispose pattern):** cancel `_sub`, cancel `_timer`, `_controller.dispose()`, `_text.dispose()`, then `super.dispose()`.

**Tightened answer:**

> The garbage collector frees objects that nothing can reach from the program's roots. So when memory keeps growing, it means my objects are still reachable. A running stream subscription, timer or animation controller is referenced by the runtime, and its callback usually captures the `State`, which keeps the whole screen in memory. Common causes are an uncancelled `StreamSubscription`, an undisposed `AnimationController` or `TextEditingController`, a running `Timer`, a listener that was never removed, a closure stored in a global or singleton, and a static collection that keeps growing. To find it, I'd take a DevTools heap snapshot, open and close the screen a few times, force a GC, snapshot again, compare, and follow the retaining path of the leftover objects. The fix is to cancel subscriptions and timers, dispose controllers and remove listeners in `dispose()`.

---
