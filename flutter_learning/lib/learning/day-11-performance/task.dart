/*
========================================================
   FLUTTER — DAY 11: PERFORMANCE
   (FINDING JANK, REBUILDS, RepaintBoundary, LISTS,
    MEMORY LEAKS, APP SIZE)
========================================================

Rules:
- Answer from memory, without looking at the lesson.
- Each answer is 2 to 4 sentences, in your own words.
- If you blank, write "blank". That tells me what to re-teach.
- Lead with the answer in your first sentence.
- After checking, mark each answer: solid / shaky / missed.
- Q1 to Q7 are the core set (about 40 minutes).
- The BONUS question is optional.

Most asked in interviews: Q1, Q2, Q4, Q6.

========================================================
STEP 0. QUICK RECALL (optional, one line each)
========================================================

a) (Mock 1 gap) Name the rendering pipeline phases in order, and
   which thread each one runs on.
b) (Day 7) go vs push in go_router.
c) (Day 6) Why not create the Future inside build?

Your answers:


========================================================
Q1. FINDING OUT WHY AN APP JANKS (MOST ASKED)
========================================================

"Your app feels janky. How do you find out why, before changing
anything?"

Your answer:
I measure before changing anything. I run the app in profile mode on a real device, ideally a low-end one, because debug mode isn't representative. Then I reproduce the jank 
with the DevTools Performance view open.
At 60 FPS each frame has about 16 milliseconds, and at 120 FPS about 8. I check whether the UI or raster thread is over budget.
If it's the UI thread, my Dart code is the problem. I look for wide rebuilds or heavy work like parsing large JSON. I push state lower, use select and const, and move 
expensive computation to an isolate with Isolate.run.
If it's the raster thread, drawing is too expensive. I check for saveLayer, opacity, clipping, shadows and large images, and use RepaintBoundary where it helps.

Finally, I profile again to confirm the fix worked


========================================================
Q2. UI-THREAD JANK (MOST ASKED)
========================================================

"What are the common causes of jank on the UI thread, and how do
you fix each one?"

Your answer:
UI-thread jank means building, layout or other Dart code is taking too long. I look for four causes.
First, too many rebuilds. I split large widgets, move state closer to where it's used, use select and add const constructors.
Second, heavy synchronous work, like parsing large JSON or sorting big lists. I move it off the UI isolate with Isolate.run or compute, and cache results instead of 
recalculating them in build. Making a function async alone doesn't move it off the UI isolate.
Third, creating futures, streams or controllers in build. I create them once, usually in initState, and dispose what needs disposing.
Fourth, expensive layout, such as intrinsic dimensions or shrinkWrap on long lists. I simplify the layout and use ListView.builder or slivers.
Then I profile again to confirm the improvement.


========================================================
Q3. RASTER-THREAD JANK
========================================================

"What causes jank on the raster thread, and how do you fix it?"

Your answer:
Raster jank means the GPU side is struggling to draw the frame, even if my Dart code is fast.
The first cause is offscreen rendering through saveLayer, from things like group opacity, ShaderMask or backdrop blur. I reduce these effects or limit the area they cover.
Second, expensive clipping and large blurred shadows, especially across many list items. I simplify them.
Third, oversized images. I request properly sized images or set cacheWidth or cacheHeight, which also saves memory.
Fourth, unnecessary repainting. I use RepaintBoundary to separate frequently changing content from static content.
Finally, first-run stutter can come from shader compilation, which Impeller largely avoids by compiling shaders ahead of time. I verify every fix by profiling on a real device.


========================================================
Q4. RepaintBoundary (MOST ASKED)
========================================================

"What is a RepaintBoundary, when does it help, and when should
you not use it?"

Your answer:


========================================================
Q5. LONG LISTS
========================================================

"How do you make a long list scroll smoothly?"

Your answer:


========================================================
Q6. MEMORY LEAKS (MOST ASKED)
========================================================

"What causes memory leaks in a Flutter app, and how do you find
and fix them?"

Your answer:


========================================================
Q7. APP SIZE
========================================================

"How can you reduce the size of a Flutter app?"

Your answer:


========================================================
BONUS (OPTIONAL)
========================================================

B1. "A screen shows a timer that updates every second, and the
    whole screen stutters. Why, and how do you fix it?"

Your answer:


========================================================
RECALL PLAN (out loud, cover the page)
========================================================

Tomorrow, in 3 days, in a week:
1. UI thread vs raster thread jank: causes and fixes.
2. What RepaintBoundary does, and when not to use it.
3. The memory leak causes and how to find them.
4. (Mock 1 gap) The pipeline phases in order, with threads.
5. (Day 10) Your story: the first release deadline, in 90 seconds.
*/
