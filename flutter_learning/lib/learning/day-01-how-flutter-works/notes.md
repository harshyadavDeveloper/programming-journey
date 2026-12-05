# Day 1: Why Flutter draws itself, the three layers, and app launch

## 60-second recap

A cross-platform framework can put pixels on screen in three ways: a WebView (HTML/CSS drawn by a browser), a native bridge (your code describes the UI and the OS draws its own widgets), or Flutter's way: the OS gives an empty surface plus touch events, and Flutter draws every pixel itself. The gains are an identical look and behavior everywhere, no UI bridge to cross, and full control of the pipeline for smooth 60/120 fps. The costs are a larger app, re-implementing platform look and accessibility, and harder embedding of native views like maps and WebView. Flutter has three layers: the framework (Dart), the engine (C++), and the embedder (thin platform shell). On launch the embedder starts the engine, the engine boots the Dart VM, the VM runs `main()`, and `main()` calls `runApp()`, which sets up the bindings, makes the widget the root of the tree, and schedules the first frame. Debug uses JIT (hot reload), release uses AOT (fast, no hot reload), and performance is judged in profile mode.

## Quick revision

| Concept                    | One line                                                                                 | Why it matters                                              |
| -------------------------- | ---------------------------------------------------------------------------------------- | ----------------------------------------------------------- |
| WebView approach           | HTML/CSS drawn by a browser                                                              | Easy, but limited by browser performance                    |
| Native bridge approach     | Code describes UI, OS draws its own widgets                                              | Native look, but a bridge sits between your code and the UI |
| Flutter's approach         | Empty surface + touch events, Flutter draws every pixel                                  | Same look everywhere, no UI bridge, full pipeline control   |
| Cost of Flutter's approach | Bigger app, re-implemented platform look and accessibility, harder native view embedding | The classic "Flutter vs React Native" tradeoff              |
| Embedder                   | Thin per-platform shell: surface, input, vsync                                           | Makes porting a small job                                   |
| Engine                     | Same C++ on every platform: Dart VM, Impeller/Skia, text layout, GPU commands            | Raw speed                                                   |
| Framework                  | Dart code you write: widgets, rendering, `setState`                                      | Readable, debuggable, hot reloadable                        |
| `main()`                   | Dart's entry point, every Dart program has one                                           | Not Flutter-specific                                        |
| `runApp()`                 | Sets up bindings, makes your widget the root, schedules the first frame                  | Flutter-specific                                            |
| JIT (debug)                | Compiled as it runs                                                                      | Enables hot reload                                          |
| AOT (release)              | Compiled to machine code beforehand                                                      | Fast startup and runtime, no hot reload                     |
| Profile mode               | AOT with profiling hooks                                                                 | Where you judge performance, on a real device               |

## Traps and corrections

- The "three ways" describe what cross-platform frameworks do. A fully native Android app just uses the OS's own widgets directly.
- Launch order: the **embedder starts the engine**, and the **engine boots the Dart VM**. The VM lives inside the engine, so the embedder doesn't boot it directly.
- "No bridge" means no bridge for **UI operations**. Flutter still uses platform channels to call native APIs like the camera or sensors.
- The three layers are split by job (speed, readability, portability), which is the real answer to "why three layers".
- A slow debug build doesn't mean a slow app. Check performance in profile mode on a real device.
- Impeller vs Skia: say "moving to Impeller, the default on iOS and recent Android as far as I know". Check the release notes for your version.

## Experiment to run

Run the same app with `flutter run` (debug) and `flutter run --profile` on a real device and compare how smooth it feels. Write down what changed.

## Interview Q&A

Self-check: Q1 solid · Q2 solid · Q3 solid except part (a), which was shaky (say "event queue" outright).

### Q1. Why does Flutter draw everything itself, and what does it cost?

Cross-platform frameworks put pixels on screen in three ways. WebView frameworks like Ionic run HTML and CSS inside a browser view. Native-bridge frameworks like React Native describe the UI in JavaScript and the OS creates and draws its own native widgets. Flutter takes the third way: the OS only gives it an empty surface and touch events, and Flutter draws every pixel itself with its own engine. It chose this for consistency and control: the UI looks and behaves the same on every device because it doesn't depend on native widgets, there is no UI bridge to cross, and owning the whole pipeline makes smooth 60 or 120 fps animation easier. The costs are a bigger app because the engine ships inside it, re-implementing platform look and accessibility, and harder embedding of native views. For example, an app built around Google Maps and a live camera preview has to embed those native views as platform views, which adds compositing complexity and can hurt performance and gesture handling compared with a fully native app.

### Q2. Name the three layers, what lives in each, and why the split.

The **framework** is written in Dart and is what developers use: widgets, rendering, animation, gestures, Material and Cupertino. The **engine** is C++: it hosts the Dart runtime, lays out text, composites layers, and turns drawing commands into GPU work. The **embedder** is the thin platform-specific shell, written mostly in each platform's own languages (Java/Kotlin and C++ on Android, Objective-C and C++ on iOS): it creates the surface, forwards touch and keyboard events, handles app lifecycle, and provides the vsync signal. The split is by job: Dart in the framework keeps it readable, debuggable, and hot reloadable, C++ in the engine gives speed, and a thin embedder makes porting small. Skia and Impeller both belong to the engine: they are the renderers that turn the framework's drawing commands into GPU work. Skia was the long-time renderer, and Impeller is the newer one that precompiles shaders to reduce shader-compilation jank.

### Q3. From app icon to first frame; main() vs runApp(); frame work and the event loop.

When you tap the icon, the OS starts the app and the embedder sets up a surface. The embedder starts the engine, the engine boots the Dart VM, and the VM runs `main()`. `main()` is just Dart's entry point. `runApp()` is the Flutter function that sets up the framework bindings if needed, attaches your widget as the root of the tree, and schedules the first frame. At the next vsync the framework builds, lays out, paints, and composites, and the engine rasterizes the result to the screen. Frame work arrives in Dart's **event queue**, not the microtask queue: the engine calls into Dart as an event, and microtasks drain after each event. Dart's main isolate runs one thing at a time, so if one `build()` takes 300 ms, a 100 ms `Timer` can't fire until the build finishes. It runs about 200 ms late, and the frame budget of about 16 ms at 60 Hz is blown, which means roughly 18 missed frames and visible jank. Debug uses JIT for fast iteration and hot reload, release uses AOT for fast startup and execution, and you judge performance in profile mode on a real device, then validate with release.

## Recall plan (out loud, cover the page)

Tomorrow, in 3 days, in a week:

1. Why does Flutter draw its own pixels, and what does it cost?
2. Name the three layers and what each does.
3. `main()` vs `runApp()`: what does each do, and what starts the Dart VM?
