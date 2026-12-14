# Day 4: The rendering pipeline, final vs const, and why const helps

## 60-second recap

Flutter only makes a frame when something asks for one (a `setState`, an animation, a scroll). At vsync it runs the pipeline: **build** (dirty elements rebuild, widgets are diffed against elements, render objects get new settings), **layout** (constraints go down, sizes go up, the parent sets the position), **paint** (render objects record drawing commands into layers, no pixels yet), **composite** (layers assembled into a scene), and **raster** (the engine, with Impeller or Skia, turns the scene into GPU work and pixels). The first four run on the UI thread in Dart, raster runs on the raster thread, and a frame has about 16 ms (60 Hz). Render object setters compare old and new values, so layout and paint run only for what really changed. `final` is assigned once at runtime, while `const` is known at compile time and is deeply immutable and canonicalized. `const` helps because when a parent rebuilds, an identical widget instance lets Flutter skip that whole subtree.

## The pipeline

| Phase     | What happens                                                                       | Thread |
| --------- | ---------------------------------------------------------------------------------- | ------ |
| Build     | Dirty elements call `build()`, widgets diffed (type + key), render objects updated | UI     |
| Layout    | Constraints down, sizes up, parent sets position                                   | UI     |
| Paint     | Render objects record drawing commands into layers                                 | UI     |
| Composite | Layers assembled into a scene (the layer tree)                                     | UI     |
| Raster    | Engine turns the scene into GPU work and pixels                                    | Raster |

## Quick revision

| Concept            | One line                                                                    | Why it matters                              |
| ------------------ | --------------------------------------------------------------------------- | ------------------------------------------- |
| Frame budget       | About 16 ms at 60 Hz, 8 ms at 120 Hz                                        | Miss it on either thread and you get jank   |
| Frames on demand   | A frame is requested only when something asks                               | Idle Flutter does no work                   |
| Layout rule        | Constraints down, sizes up, parent sets position                            | One pass, roughly linear in widget count    |
| Tight constraints  | Min equals max, so the child has no choice                                  | Why a Container's width can be ignored      |
| Setters            | Compare old and new, then `markNeedsLayout` or `markNeedsPaint`             | Layout and paint run only for what changed  |
| Boundaries         | Relayout and repaint boundaries limit how far work spreads                  | Part of why updates stay cheap              |
| UI thread jank     | Heavy `build`, big layout, synchronous compute                              | Fix: isolates, narrower `setState`, `const` |
| Raster thread jank | `saveLayer` (Opacity, clips), heavy shadows, big images, shader compilation | Fix: simplify visuals, resize images        |
| `final`            | Assigned once, value may be computed at runtime, object may be mutable      | `final now = DateTime.now();`               |
| `const`            | Compile-time value, deeply immutable, canonicalized                         | `const now = DateTime.now();` is an error   |
| Why `const` helps  | Identical instance means `updateChild` skips the subtree                    | No build, no comparison below it            |

## Traps and corrections

- **Q3:** you wrote that raster is "often skipped" when nothing visible changed. I'd leave that out. What is safe to say is that layout and paint are skipped for render objects that weren't marked dirty. Whether the engine re-rasterizes is an engine detail.
- **Q6:** you wrote that "every widget inside the subtree must be const to benefit." That's not right. Only the const widget's own **constructor arguments** must be constant (including widgets passed as arguments, like `child:`). What its own `build()` creates doesn't matter, because `build()` isn't called at all when the instance is identical. `Child('const')` in Q7 is the proof: it builds `Text(label)` with a non-const `label`, yet it is still skipped.
- `const` only helps when a **parent** rebuilds. A const widget still rebuilds if it is dirty itself (its own `setState`) or an inherited widget it depends on changes.
- Layout is one pass except for intrinsic-size widgets like `IntrinsicHeight` and `IntrinsicWidth`, which force extra passes and are expensive.
- Written answers are accurate but long. Say the short versions below.

## Experiment to run

Run the `Parent` and `Child` code from Q7 and compare with your prediction. Then change `Child` so its `build()` creates a non-const widget inside it, and confirm the const `Child` still isn't rebuilt on a parent rebuild.

## Interview Q&A (say each in about 60 to 90 seconds)

**Q1. The rendering pipeline.** It runs when a frame is requested, for example after `setState`. At vsync Flutter runs build (dirty elements rebuild, widgets are diffed, render objects updated), layout (constraints down, sizes up, parent sets position), paint (render objects record drawing commands into layers, no pixels yet), composite (layers assembled into a scene), and raster (the engine turns the scene into GPU work and pixels). The first four run on the UI thread in Dart, raster runs on the raster thread, and a frame has about 16 ms. Relayout and repaint boundaries limit how far the work spreads.

**Q2. Constraints go down.** The parent gives each child a min and max width and height. The child picks a size inside those limits and reports it up. The parent sets the position, because the child doesn't know where it sits. It's designed this way so each render object is visited about once, making layout a single, roughly linear pass with no negotiation. The tradeoff is that a child can't exceed its constraints, which is why a Container's width can be ignored when the parent forces tight constraints.

**Q3. From setState to pixels.** `setState` runs the callback, marks the element dirty, and schedules a frame. At vsync only the dirty elements rebuild. Widgets are compared by type and key, and render object setters compare old and new values. A changed value marks the render object for layout if size or position is affected, or for paint if it's only visual. Layout and paint run only for those, then the layers are composited and the raster thread draws. If nothing visible changed, the cheap widget rebuild happens, but no render object is marked dirty, so layout and paint are skipped.

**Q4. Threads and jank.** The UI thread runs Dart (build, layout, paint) and produces the layer tree. The raster thread turns it into pixels on the GPU. There are also the platform thread and an IO thread. Jank is a missed frame deadline. On the UI thread it comes from heavy work in `build`, rebuilding too much, or expensive layout. The fixes are isolates, a narrower `setState`, and `const`. On the raster thread it comes from expensive drawing like `saveLayer` operations (Opacity, clips), big images, heavy shadows, and shader compilation. I find out which thread by profiling in profile mode with DevTools.

**Q5. final vs const.** Both mean the variable can't be reassigned, but `final` is assigned once at runtime, while `const` must be known at compile time. `final now = DateTime.now();` works, but `const now = DateTime.now();` doesn't. A final object can still be mutated (a final list can be added to), but a const object is deeply immutable and canonicalized, so identical const values share one instance. `const` implies `final`.

**Q6. Why const helps.** When a parent rebuilds, a const widget is the same instance as before. In `Element.updateChild`, Flutter sees the new widget is identical to the old one and returns immediately. So it skips allocating a widget, skips updating the element, and skips calling `build` on the whole subtree. It only matters when a parent rebuilds, and only the const widget's constructor arguments need to be constant.

**Q7. Const vs non-const child.** At start: `--- parent build ---`, `build Child(const)`, `build Child(non-const)`. After one tap: `--- parent build ---` and `build Child(non-const)`. The const child is the identical instance, so it's skipped. The non-const child is a new object, so identity fails, `canUpdate` passes, the element is reused and updated, and its `build` runs again.

**Bonus: why prefer a widget class over a helper method?** A widget class with a `const` constructor can be skipped on rebuilds. A helper method like `_buildHeader()` can't be const, so it runs again every time the parent rebuilds.

## Recall plan (out loud, cover the page)

Tomorrow, in 3 days, in a week:

1. The pipeline phases in order, and what each does.
2. Constraints go down, sizes go up, parent sets position: why?
3. `final` vs `const`, with an example.
4. Why does `const` skip work in a rebuild, and what must be constant?
5. (Day 3) The lifecycle order, creation to removal.
