/*
========================================================
   FLUTTER — DAY 01: WHY FLUTTER DRAWS ITSELF,
   THE THREE LAYERS, AND APP LAUNCH
========================================================

Rules:
- FIRST write 5 to 8 rough lines from memory (messy is fine).
- Then answer Q1 to Q3 from memory. Check against the lesson after.
- After checking, mark each answer: solid / shaky / missed.

Most asked in interviews: all three. Q1 and Q3 especially.

========================================================
Q1. WHY FLUTTER DRAWS EVERYTHING ITSELF
========================================================

"There are three ways a cross-platform framework can put pixels on
screen. Name them. Which one does Flutter use, why did it choose
that, and what does it cost? Give one real situation where the cost
matters."

Your answer:

- Cross-platform frameworks generally use three approaches to render UI.
1. WebView-based rendering: Frameworks like Ionic use HTML, CSS, and JavaScript. The UI is rendered inside a WebView using the browser's rendering engine.
2. Native rendering: Frameworks like React Native use native platform views. The framework describes the UI, and the platform renders the corresponding native components.
3. Custom rendering: Flutter follows this approach. Instead of relying on native widgets, Flutter draws its UI using its own rendering engine. The operating system provides 
a surface on which Flutter renders the pixels.

- The main reason is consistency and control. Since Flutter controls its rendering pipeline, the UI can look and behave consistently across Android and iOS without 
depending on the availability or implementation of native widgets. It also gives Flutter greater control over animations, layout, and rendering performance.

- Application size can be larger because Flutter includes its engine and framework code.
Native platform views, such as Google Maps or WebViews, require additional integration and can introduce performance complexities.
Native platform appearance and behaviour don't come automatically; Flutter needs to implement them.

- Suppose we're building a Flutter application that heavily relies on native Google Maps and camera previews. Integrating these native views into Flutter's rendering system 
can introduce additional complexity compared with building the same functionality directly using native Android or iOS development.


========================================================
Q2. THE THREE LAYERS
========================================================

"Name Flutter's three layers. What lives in each, what language is
each written in, and why is Flutter split this way? Where do
Skia / Impeller fit?"

Your answer:
- Flutter has three architectural layers: Embedder, Engine, and Framework.
1. The Embedder is the platform-specific layer that connects Flutter with the operating system.
Its responsibilities include:
  Creating the rendering surface.
  Forwarding input events such as touch and keyboard events.
  Handling application lifecycle.
  Providing VSync signals to coordinate frame rendering.
  Its implementation language depends on the target platform.

2. The Engine is the low-level layer responsible for executing Dart code and providing rendering infrastructure.
Its responsibilities include:
  Hosting the Dart runtime.
  Handling graphics, text rendering, and compositing.
  Communicating with the GPU to render frames.
  Providing low-level services to the Framework.
  It is primarily written in C++.

3. The Framework is the high-level layer developers interact with daily.
It provides:
  Widgets and the widget tree.
  State management mechanisms such as setState.
  Layout and rendering abstractions.
  Animation APIs.
  Material and Cupertino components.
  It is primarily written in Dart

The separation provides clear responsibilities and portability. The Framework provides developer-friendly UI APIs, the Engine handles performance-intensive rendering and 
execution, and the Embedder adapts Flutter to the underlying operating system. This allows Flutter to reuse most of its Framework and Engine across platforms while 
providing platform-specific integration through the Embedder.

Both belong to the Engine layer.

Skia is the graphics library Flutter historically used for rendering. Impeller is Flutter's newer rendering backend, designed to provide more predictable rendering 
performance and reduce shader-compilation jank.

========================================================
Q3. FROM APP ICON TO FIRST FRAME
========================================================

"Walk through what happens from tapping the app icon to the first
frame on screen. What is the difference between main() and
runApp()?"

Then connect it to your Dart Day 01 notes:
a) When the OS asks for a new frame, which of the two Dart queues
   does that work arrive in?
b) A Timer(100 ms) is waiting while one build() takes 300 ms.
   What happens to the timer, and to the frame after it?

Also: why does Dart use JIT in debug and AOT in release, and which
mode should you use to judge performance?

Your answer:

- When a user taps the application icon, the operating system starts the application process and launches the Flutter Embedder.
The Embedder initializes the platform integration and provides a rendering surface. It then starts the Flutter Engine, which initializes the Dart runtime and the necessary 
Flutter services. Once initialization is complete, Dart executes the application's main() function.

- main() is the entry point of a Dart application. It is responsible for starting our Dart code.
runApp() is a Flutter function that attaches the supplied widget as the root of the widget tree. It initializes the Flutter binding if necessary and schedules the initial 
framework rendering. The framework then builds the widget tree, performs layout, painting and compositing, and the engine renders the resulting frame onto the screen.

- Dart has two queues: the microtask queue and the event queue.
The microtask queue has higher priority and is processed before the next event queue event. Frame-related callbacks are delivered through the platform dispatcher and 
are not ordinary microtasks. Timer callbacks and other asynchronous events are also processed through the event queue.

- Dart's main isolate executes synchronous code one operation at a time.
If build() takes 300 ms, it blocks the isolate. Even though the timer becomes due after 100 ms, its callback cannot execute until the current synchronous work finishes.
The same blockage prevents the isolate from processing subsequent frame work on time, causing missed frame deadlines and visible jank.

- Flutter uses JIT compilation in debug mode because it supports hot reload, making development faster.
- In release mode, Dart code is compiled ahead of time into native machine code. This provides optimized execution without runtime compilation overhead.
- We use Profile mode to evaluate application performance because it uses AOT compilation while retaining profiling capabilities. Release mode can then be used for 
final production validation.


========================================================
RECALL PLAN (out loud, cover the page)
========================================================

Tomorrow, in 3 days, in a week:
1. Why does Flutter draw its own pixels, and what does it cost?
2. Name the three layers and what each does.
3. main() vs runApp(): what does each one do?
*/
