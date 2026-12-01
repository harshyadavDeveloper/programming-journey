/*
========================================================
   DART — DAY 11: JIT/AOT, HOT RELOAD, GARBAGE COLLECTION
========================================================

All answers are in words. Q7 is a small practical to run.

========================================================
Q1. JIT vs AOT
========================================================

"What are JIT and AOT compilation? Which one does Flutter use
in debug mode and which in release? Why does Flutter use
both?"

Your answer:

JIT stands for Just-In-Time compilation, where code is compiled during runtime. Flutter uses JIT in Debug mode. It allows developers to modify Dart code and apply 
changes to the running application through Hot Reload without rebuilding and reinstalling the entire application. This makes development faster and more productive.

AOT stands for Ahead-Of-Time compilation, where Dart code is compiled into native machine code before the application starts executing. Flutter uses AOT in Profile 
and Release modes for native mobile applications. Since the code is already compiled, the application avoids runtime JIT compilation overhead and generally gets better 
startup and runtime performance.

The main reason Flutter uses both is to provide a productive development experience with JIT and better production performance with AOT

*/

/*
========================================================
Q2. FLUTTER BUILD MODES
========================================================

"Explain debug, profile and release modes. Why shouldn't you
judge your app's performance in debug mode, and where do you
measure it instead?"

Your answer:

Flutter provides three build modes: Debug, Profile and Release.

Debug mode is used during development. For native applications, it uses JIT compilation and supports Hot Reload, assertions, debugging and development tools. 
However, it has additional overhead, so its performance isn't representative of production.

Profile mode uses AOT compilation for native applications. It is designed for performance testing. It removes most debugging overhead while retaining profiling 
capabilities, making it closer to Release mode.

Release mode is used for production. It uses AOT compilation, applies optimizations such as tree shaking, disables assertions and minimizes debugging overhead.

We shouldn't judge production performance in Debug mode because its additional checks and instrumentation can affect execution and rendering. Instead, we should use 
Profile mode and Flutter DevTools to analyze frame rendering, CPU, memory and performance bottlenecks.

*/

/*
========================================================
Q3. HOT RELOAD, HOT RESTART, FULL RESTART
========================================================

"What's the difference between hot reload, hot restart and a
full restart? What happens to the app state in each? Why does
hot reload only work in debug mode?"

Then say which one you need after each change:
a) You changed the color of a Text widget in build().
b) You changed code inside initState().
c) You changed the initial value of a global variable.
d) You added native Android (Kotlin/Java) code.

Your answer:

Hot Reload injects updated Dart code into the running Dart VM and rebuilds the widget tree without restarting the application. It preserves the existing application 
state and doesn't rerun main() or initState().

Hot Restart restarts the Dart application, executes main() again and recreates the widget tree. It resets the in-memory application state but generally keeps the 
native application process running.

Full Restart stops and starts the application again. It is required for native code changes because those changes need a new native build.

Hot Reload works in Debug mode because it relies on the Dart VM's runtime code-loading capabilities, which aren't available in the normal AOT execution used by 
Profile and Release modes.

for a: hot reload
    b: hot restart
    c: hot restart
    d: full restart

*/

/*
========================================================
Q4. SCENARIO — "NOTHING CHANGED AFTER HOT RELOAD"
========================================================

"A teammate edits initState and a global constant, hot reloads,
and says the app is broken because nothing changed. What do
you tell them, and why does this happen?"

Your answer:
I would explain that Hot Reload preserves the existing application state and doesn't rerun initState() or global variable initialization. Therefore, changes 
inside those initialization sections might not be reflected. We need a Hot Restart because it restarts Dart execution, reruns main() and recreates the widget tree 
with the updated initialization code.
*/

/*
========================================================
Q5. DART FOR MOBILE vs WEB
========================================================

"How does Dart code end up running on a phone, and how does it
run in a browser? What does 'tree shaking' mean?"

Your answer:

Dart uses different compilation strategies depending on the target platform.

For native mobile applications, Dart code is compiled into native machine code using AOT compilation in Profile and Release modes. This machine code is packaged with 
the Flutter engine and runs on the Android or iOS device. Flutter doesn't convert Dart code into Java, Kotlin or Swift.

For Flutter Web, Dart code is compiled into JavaScript using dart2js or into WebAssembly using the Wasm compilation pipeline. The browser then executes the generated 
JavaScript or WebAssembly.

Tree shaking is a compiler optimization that removes unreachable or unused code from the final application during compilation. It helps reduce application size and 
avoids packaging code that the application doesn't need.

*/

/*
========================================================
Q6. GARBAGE COLLECTION AND LEAKS
========================================================

"How does garbage collection work in Dart? What is a memory
leak in Dart, give two examples in Flutter, and how do you fix
and find them?"

Your answer:
Dart uses automatic garbage collection, so developers don't manually free memory. The garbage collector identifies objects that are no longer reachable from the 
program's roots and reclaims their memory. "Reachable" means some variable, list, listener or closure still points to it.

Dart uses generational garbage collection. Newly allocated objects are placed in the young generation, where short-lived objects are collected frequently. 
Objects that survive collections can be promoted to the old generation.

A memory leak occurs when an object is no longer needed but remains reachable, preventing garbage collection.

In Flutter, common examples include forgetting to dispose an AnimationController or TextEditingController, and forgetting to cancel a StreamSubscription or timer.

We prevent these leaks by disposing controllers, cancelling subscriptions and timers, and removing listeners in the appropriate lifecycle methods. We can investigate 
leaks using Flutter DevTools Memory view by inspecting heap usage, object allocations and retaining paths.

*/

/*
========================================================
Q7. PRACTICAL — SEE JIT vs AOT YOURSELF
========================================================

1. Make hello.dart with: void main() => print('hi');
2. Run: dart run hello.dart     (note how long it takes)
3. Compile: dart compile exe hello.dart -o hello_exe
4. Run: ./hello_exe             (note how long it takes)

Write down:
- What did you observe about the startup time?
- What kind of file is hello_exe, and how big is it?
- Which of the two is JIT and which is AOT, and how can you
  tell?

Your answer:

I experimented with both dart run and dart compile exe.

dart run uses Dart's JIT-based development execution workflow, whereas dart compile exe compiles the program ahead of time into a standalone native executable.

I observed that the compiled executable was approximately 6 MB, even though the program only printed a single line. This is because the executable also includes the 
necessary runtime components.

Both programs had almost identical execution times in my experiment because the program was extremely small, so runtime and process startup overhead dominated. 
Generally, AOT avoids runtime JIT compilation overhead, but a tiny program isn't sufficient to demonstrate a meaningful performance difference.

*/

/*
========================================================
END OF DAY 11 — REFLECTION (optional)
========================================================

========================================================
*/
