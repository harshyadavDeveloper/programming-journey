/*
========================================================
   FLUTTER — DAY 04: THE RENDERING PIPELINE,
   final VS const, AND WHY const HELPS
========================================================

Rules:
- Answer from memory, without looking at the lesson.
- Each answer is 2 to 4 sentences, in your own words.
- If you blank, write "blank". That tells me what to re-teach.
- Lead with the answer in your first sentence.
- After checking, mark each answer: solid / shaky / missed.
- About 35 to 40 minutes in total.

Most asked in interviews: Q1, Q2, Q5, Q6.

========================================================
Q1. THE RENDERING PIPELINE (MOST ASKED)
========================================================

"How does Flutter's rendering pipeline work? Name the phases in
order and say what each one does."

Your answer:
When state changes, I call setState, which marks the element dirty and asks the engine for a frame. On the next vsync, Flutter runs the pipeline:

Build: dirty elements call build(), producing new widgets. The framework diffs them against the Element tree and updates or replaces elements, which updates the RenderObjects.
Layout: the render tree is laid out. Constraints go down from parent to child, sizes go up from child to parent, and the parent decides the child's position.
Paint: render objects record drawing commands (text, colors, images) onto layers. No pixels yet.
Composite: the layers are assembled into a single scene.
Raster: the engine (Impeller or Skia) sends the scene to the GPU, which turns it into pixels on screen.

Build, layout, paint and composite run on the UI thread in Dart, and raster runs on the raster thread. Flutter keeps this cheap by only rebuilding dirty subtrees, and by 
using relayout and repaint boundaries to limit how far work spreads. To hit 60fps, a frame has to finish within about 16ms.


========================================================
Q2. CONSTRAINTS GO DOWN (MOST ASKED)
========================================================

"Explain 'constraints go down, sizes go up, the parent sets the
position'. Why was layout designed this way?"

Your answer:

Flutter's layout rule is: constraints go down, sizes go up, and the parent sets the position.

First, the parent passes constraints to each child, which are a range: a minimum and maximum width and height. Second, the child picks a size within those constraints 
and reports it back up. Third, the parent decides where to position the child, because the child doesn't know where it sits.

For example, a parent gives a child constraints up to 200x200. The child decides it needs 100x150, which is inside the range, so it reports that. The parent then 
places it, maybe centered or at the top left. If the parent had given tight constraints, say exactly 200x200, the child would have no choice and would be forced to 
that size. That's why a Container(width: 50) can seem to be ignored when its parent forces a different size.

Flutter was designed this way for performance and simplicity. Each widget is visited once on the way down and once on the way up, so layout is a single pass that is 
roughly linear in the number of widgets. There's no negotiation or repeated measuring, which keeps layout fast even for deep trees. The cost is that a child can't 
choose its own position or exceed its constraints, but that predictability is what makes layout easy to reason about


========================================================
Q3. FROM setState TO PIXELS
========================================================

"Trace what happens from setState to pixels on screen. Which
phases are skipped if nothing visible changed?"

Your answer:
When setState is called, it runs the callback, marks the Element dirty, and schedules a frame. At the next vsync, Flutter runs the frame in phases.

First is build. Only the dirty Elements rebuild. Each produces new widgets, and Flutter compares them with the old ones by runtime type and key. If they match, the 
Element is reused and the RenderObject is updated with the new configuration.

The RenderObject's setters compare old and new values. If a value is unchanged, nothing happens. If it changed, the setter marks it dirty: markNeedsLayout if it 
affects size or position, or markNeedsPaint if it is only visual, like a color.

Then comes layout, where only dirty RenderObjects recompute size and position, following constraints down and sizes up. Then paint, where dirty RenderObjects record 
drawing commands into layers, with repaint boundaries limiting how far this spreads. Then compositing, which assembles the layers, and finally raster, where the engine 
turns them into pixels on the GPU.

If nothing visible changed, only the cheap part happens: the widgets are rebuilt and compared. The setters find no difference, so no RenderObject is marked dirty, and 
layout, paint and often raster are skipped. That's why rebuilding widgets is cheap, and why const widgets and small setState scopes help even more


========================================================
Q4. THREADS AND JANK
========================================================

"Which threads take part in producing a frame, and what causes
jank on each of them?"

Your answer:
Two main threads produce a frame. The UI thread runs the Dart code: build, layout and paint, and it outputs a layer tree. The raster thread takes that layer tree 
and turns it into pixels using Impeller or Skia, then sends it to the GPU. There is also the platform thread, which handles native code and vsync, and an IO thread for 
work like image decoding.

Jank is a missed frame deadline, about 16 ms at 60 fps. On the UI thread, it's caused by slow Dart work: heavy computation or parsing inside build, rebuilding too 
much, or expensive layout. The fix is to move heavy work to an isolate with compute, narrow setState, and use const. On the raster thread, it's caused by expensive 
drawing: saveLayer operations like Opacity and clips, big images, heavy shadows, and shader compilation on first use. The fix is to simplify visuals, resize images, 
and use Impeller.

To know which thread is the problem, I profile in profile mode with DevTools, which shows UI and raster times separately.


========================================================
Q5. final VS const (MOST ASKED)
========================================================

"What is the difference between final and const in Dart? Give an
example that is allowed with final but not with const."

Your answer:
Both final and const mean the variable can't be reassigned. The difference is when the value is known.

A final variable is assigned once, but its value can be computed at runtime. For example, final time = DateTime.now(); is allowed, but const time = DateTime.now(); is 
a compile error, because the value isn't known until the app runs. Also, a final object can still be mutated: a final list can have items added or removed, you just 
can't assign a different list to it.

A const value must be known at compile time, and the object is deeply immutable, so const list = [1, 2] can't be modified even by add. Const objects are also 
canonicalized: two identical const values share a single instance in memory. const implies final, but not the other way round.

In Flutter, const matters for performance. A const Text('Hi') is built once and reused, and during a rebuild Flutter sees the identical instance and can skip 
rebuilding that subtree. To use const on a class, it needs a const constructor with all final fields.


========================================================
Q6. WHY const HELPS (MOST ASKED)
========================================================

"Why does const improve performance in Flutter? What exactly
does the framework skip?"

Your answer:
const helps because Flutter can skip work when it sees the identical widget instance.

When a parent rebuilds, it normally creates new widget objects, and Flutter has to compare each one with the old widget through the Element tree. A const widget is 
created once at compile time and canonicalized, so on every rebuild the parent returns the same instance. In Element.updateChild, Flutter checks whether the new widget 
is identical to the old one, and if it is, it returns immediately.

So the framework skips allocating the widget, skips updating the Element, and skips calling build on the entire subtree below it, which also means no RenderObject 
comparisons, layout or paint for that part. The saving is memory allocations and rebuild work, and it grows with the size of the subtree.

It only matters when a parent rebuilds, and every widget inside the subtree must be const to benefit. It doesn't make layout or painting faster when they do run. 
It just avoids doing the rebuild at all.


========================================================
Q7. PREDICT: const VS NON-CONST CHILD
========================================================

class _ParentState extends State<Parent> {
  @override
  Widget build(BuildContext context) {
    debugPrint('--- parent build ---');
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Child('const'),
          Child('non-const'),
          ElevatedButton(
            onPressed: () => setState(() {}),
            child: const Text('rebuild parent'),
          ),
        ],
      ),
    );
  }
}

class Child extends StatelessWidget {
  const Child(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    debugPrint('build Child($label)');
    return Text(label);
  }
}

"At app start, which lines print? After ONE tap on the button,
which lines print, and why?"


(Run it after you answer, in your separate app, and compare.)
answer:
At app start:
--- parent build ---
build Child(const)
build Child(non-const)

After one tap:
--- parent build ---
build Child(non-const)

At app start, everything builds once, so it prints parent build, then build Child(const), then build Child(non-const).

After one tap, setState marks the parent dirty and its build runs again, so parent build prints. The parent creates its children again. For const Child('const'), it 
returns the same canonicalized instance as before. In Element.updateChild, Flutter sees the new widget is identical to the old one and returns immediately, so it 
skips the update and doesn't call build on that Child. For Child('non-const'), the parent creates a new object, so the identity check fails. Flutter falls back to 
canUpdate, which passes because the type and key match, so it reuses the Element, updates it, and calls build again, which prints build Child(non-const).

So after one tap you see parent build and build Child(non-const), and never the const one


========================================================
RECALL PLAN (out loud, cover the page)
========================================================

Tomorrow, in 3 days, in a week:
1. The pipeline phases in order, and what each does.
2. Constraints go down, sizes go up, parent sets position: why?
3. final vs const, with an example.
4. Why does const skip work in a rebuild?
5. (Day 3) The lifecycle order, creation to removal.
*/
