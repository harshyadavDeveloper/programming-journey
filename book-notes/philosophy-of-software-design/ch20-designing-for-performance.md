```text
==================================================
DAY: Saturday | DATE: 19/12/2026 | CHAPTER 20: Designing for Performance
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Details in 20.3 are from memory: check.)
Clean design and good performance are mostly compatible: simpler code is
usually faster too, so do not trade simplicity for speed without a real
reason. Know roughly which operations are expensive so the natural design
is efficient. Before optimizing, measure, because intuition is unreliable.
When something is slow, redesign around the critical path (the code that
runs in the common case) and make it as small and simple as possible.

SECTION NOTES
20.1 How to think about performance: do not ignore it and do not obsess.
     Learn the rough cost of basic operations (network calls, disk I/O,
     dynamic memory allocation, cache misses) so I can pick the efficient
     option when two designs are equally clean. Give up simplicity only for
     a significant speedup, not a tiny one.
20.2 Measure before (and after) modifying: even experienced developers
     guess wrong about what is slow. Profile first to find the real
     bottleneck. Measure again afterwards, since many "optimizations"
     change nothing or make things worse.
20.3 Design around the critical path: ask what the smallest amount of work
     is that must happen in the common case, then restructure so the
     critical path contains only that. Move special cases and rare work off
     the common path. A radically simpler critical path is usually faster
     and simpler to read.
20.5 Conclusion: simple designs are usually fast. Focus effort on the
     critical path, measure, and avoid adding complexity for tiny gains.

MEMORY HOOKS
- Simple is usually fast.
- Measure, do not guess. Measure again after the change.
- Shrink the critical path: do the minimum in the common case.

EXAMPLE (required)
  // Measure: flutter run --profile on a real device, then DevTools
  // (debug mode timings are misleading).
  // Awareness: one network call per list item is expensive -> batch it.
  // Critical path: keep build() minimal. Parse big JSON outside build, in
  // an isolate (compute()), and use const widgets and ListView.builder so
  // each frame does little work.

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. how big a
speedup justifies extra complexity.)

RECALL QUESTIONS (answer from memory first, then check below)
1. How do clean design and performance relate?
2. Why measure before optimizing, and again afterwards?
3. What is the critical path?
4. How do you design around it?
5. When is it worth giving up simplicity for speed?

ANSWERS (cover this until you have tried)
1. Mostly compatible. Simpler code is often faster.
2. Guesses about slowness are often wrong. Measuring after shows whether
   the change actually helped.
3. The code that runs in the common case.
4. Reduce it to the minimum work and move special cases off it.
5. Only for a significant speedup, not a small one.

REVIEW ON: 20/12/2026 (+1) | 22/12/2026 (+3) | 26/12/2026 (+7) | 09/01/2027 (+21)
==================================================
```
