# Day 11: JIT vs AOT, Hot Reload vs Hot Restart, Garbage Collection

## The 3 sentences to remember

1. **AOT** = code turned into machine code **before** the app runs. Fast app, slow to change.
2. **JIT** = code turned into machine code **while** the app runs. Slower at start, but code can be changed on the fly. That's what makes **hot reload** possible.
3. **Garbage collector** = removes objects **nothing can reach**. A memory leak = something still holds a reference you no longer need.

## The restaurant story (remember this)

- **AOT = packed lunch.** Cooked at home before leaving. Eating is instant, but changing the recipe means cooking again (slow rebuild).
- **JIT = chef cooking in front of the customer.** Cooked when ordered. Slower start, more kitchen space, but the chef can change the recipe during service.
- **Hot reload** = "use less salt from now on". People already eating (state) stay; new dishes use the new recipe.
- **Hot restart** = clear all tables and start service again with the new recipe. State gone.
- **Full restart** = rebuild the whole restaurant (reinstall the app). Needed when native code changes.
- **GC** = the cleaner who removes plates nobody is holding. **Memory leak** = someone still holds a plate they'll never use.

## What "compile" means

- The phone's chip doesn't understand Dart. Dart must become **machine code**. The only question is **when**: before the app runs (AOT) or while it runs (JIT).

## JIT

- The Dart VM starts running code right away, watches which code runs often ("hot" code) and optimizes it as it goes (warm-up).
- **Gets:** very fast development loop (hot reload), good debugging.
- **Costs:** slower start and slower at first; **more memory** (the compiler/VM lives inside the app); some platforms don't allow creating machine code while running (iOS is the known example).

## AOT

- The whole program becomes machine code **before** the app is installed. No compiling, no warm-up when the user opens it.
- **Gets:** fast startup, predictable speed, smaller app (no compiler shipped, unused code removed = **tree shaking**).
- **Costs:** **no hot reload** (code is frozen machine code), slower build (all work upfront).
- Demo (my run): tiny program JIT (`dart run`) ~0.54 s vs AOT exe ~0.00 s. Heavy loop JIT ~1.10 s vs AOT ~0.33 s (JIT includes the compile step). `dart compile exe` makes a native ELF file (~6.3 MB). Same program compiled to JavaScript: ~12 KB.

## Flutter build modes

| Mode        | Dart runs as | For                                                                                    |
| ----------- | ------------ | -------------------------------------------------------------------------------------- |
| **Debug**   | **JIT**      | Developing. Hot reload works, asserts on, DevTools debugging. Slow and big on purpose. |
| **Profile** | **AOT**      | Measuring performance on a **real device**. Close to release, some profiling tools on. |
| **Release** | **AOT**      | What users get. Fastest, smallest, no debugging.                                       |

- Flutter uses both: JIT for a fast dev loop, AOT for a fast app.
- **Never judge performance in debug.** Test in profile mode on a real device.
- Web: Dart compiles to **JavaScript** (or WebAssembly) instead of native machine code.

## Hot reload / hot restart / full restart

- **Hot reload:** injects changed code into the **running** Dart VM; the VM updates classes; Flutter **rebuilds all existing widgets**. App continues where it was, **state kept**. Only works on debug-mode apps.
- **Hot restart:** loads changes and **restarts the app** from `main()`. **State lost.**
- **Full restart:** stop and run again; whole app rebuilt and reinstalled.
- **Why hot reload needs debug (JIT):** only a VM that compiles while running can accept new code mid-run. AOT code is frozen.

|                     | Hot reload | Hot restart | Full restart |
| ------------------- | ---------- | ----------- | ------------ |
| Speed               | fastest    | fast        | slowest      |
| State               | **kept**   | **lost**    | lost         |
| Re-runs `main()`    | no         | yes         | yes          |
| Re-runs `initState` | no         | yes         | yes          |

## "I changed X, what do I do?"

| What I changed                                                                | Use              |
| ----------------------------------------------------------------------------- | ---------------- |
| UI code in `build` (text, colors, layout)                                     | **Hot reload**   |
| `initState` or `main()`                                                       | **Hot restart**  |
| Global variable / `static` initializer (treated as state, not re-initialized) | **Hot restart**  |
| `enum` <-> class, generic type declaration                                    | **Hot restart**  |
| Native code (Kotlin/Java/Swift/ObjC), manifest, new native plugin             | **Full restart** |
| Compile error                                                                 | Fix it first     |

- **Classic confusion:** changed `initState`, hot reloaded, nothing happened. Hot reload keeps the existing `State` object, so `initState` and `main()` don't re-run. Do a **hot restart**.

## Garbage collection

- Dart frees memory automatically. GC removes objects that **nothing can reach** (no variable, list, listener or closure points to it).
- **Young space:** new objects. Most die young (e.g. **widgets** rebuilt constantly). Cleaned **often and quickly**.
- **Old space:** long-lived objects (controllers, caches). Cleaned **less often**.
- Dart uses a **tracing** GC (not reference counting like Swift ARC), so no "retain cycle" worries.
- **Memory leak in Dart** = I forgot to let go of a reference, so the object stays reachable. Causes: un-cancelled **stream subscription**, undisposed **controller** (`AnimationController`, `TextEditingController`, `StreamController`), un-removed **listener**, a running **Timer**, a **static/global list** that keeps growing.
- **Fix:** `dispose()`: cancel subscriptions and timers, close controllers, remove listeners. **Find leaks** with the DevTools **Memory** tab.
- Keep `build` light and use `const` widgets so there's less garbage.

## Traps

- Judging performance in debug.
- Expecting hot reload to re-run `initState`, `main()` or global initializers.
- Hot reloading after native changes.
- Thinking you free memory in Dart.
- Forgetting `dispose()`.

## Recall plan (out loud, cover the page): tomorrow, in 3 days, in a week

1. What are JIT and AOT? Which does Flutter use in debug and release?
2. Why does hot reload need debug mode?
3. Hot reload vs hot restart vs full restart: what happens to state?
4. Why didn't my `initState` change show up after a hot reload?
5. What is a memory leak in Dart, and what is the fix?

## 60-second recap

- AOT = compile before running (fast app, no hot reload). JIT = compile while running (slower, hot reload).
- Debug = JIT, profile/release = AOT. Never judge performance in debug.
- Hot reload keeps state and doesn't re-run `initState`/`main()`. Hot restart resets state. Full restart for native changes.
- GC removes unreachable objects. A leak = still holding a reference. Fix with `dispose()`.

## Interview Q&A (Day 11)

**JIT vs AOT, and why both**

- JIT = compiled while running: slower start, warm-up, but enables hot reload. AOT = native machine code before running: fast start, predictable speed, smaller (no compiler shipped), no hot reload. Debug = JIT. Profile and release = AOT. Both: fast dev loop + fast production app.

**Build modes**

- Debug: JIT, hot reload, asserts, DevTools; slow on purpose. Profile: AOT, measure performance on a **real device**. Release: AOT, optimized, tree shaking, no asserts. Never judge performance in debug.

**Reload / restart**

- Hot reload keeps state and doesn't re-run `main()` or `initState`. Hot restart re-runs `main()` and resets state. Full restart rebuilds/reinstalls: state lost, needed for native changes.
- Hot reload needs JIT because only a VM that compiles while running can load new code mid-run.
- Text color in `build` -> hot reload. `initState` -> hot restart. Global variable initial value -> hot restart. Native Android code -> full restart.

**Nothing changed after hot reload**

- Say global/static **variable** initializers (not `const`): they're treated as state and not re-initialized. A **`const`** value change IS picked up by hot reload. Trap: `const foo = 1; final bar = foo;` changing `foo` doesn't update `bar`.

**Mobile vs web**

- Mobile: AOT to native machine code packaged with the Flutter engine. Not converted to Java/Kotlin/Swift. Web: JavaScript (dart2js) or WebAssembly. Tree shaking removes unused code.

**GC and leaks**

- Tracing, generational GC (young = frequent and cheap, old = rarer). Not reference counting like Swift. Leak = still-reachable object: undisposed controllers (`AnimationController`, `TextEditingController`), un-cancelled `StreamSubscription`/`Timer`, un-removed listeners. Fix with `dispose()`. Find with DevTools Memory (heap, allocations, retaining paths).

**JIT vs AOT practical (measure properly)**

- `time dart run hello.dart` vs `time ./hello_exe` (repeat 3 times). Tiny program shows the **startup** difference. A heavy loop shows the **speed** difference (my run: 300M-step loop ~1.10 s JIT vs ~0.33 s AOT).
- `file hello_exe`: native executable (ELF on Linux, Mach-O on macOS, .exe on Windows), ~6 MB because the runtime is inside. Self-contained, needs no Dart SDK.
