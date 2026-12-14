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


========================================================
Q3. FROM setState TO PIXELS
========================================================

"Trace what happens from setState to pixels on screen. Which
phases are skipped if nothing visible changed?"

Your answer:


========================================================
Q4. THREADS AND JANK
========================================================

"Which threads take part in producing a frame, and what causes
jank on each of them?"

Your answer:


========================================================
Q5. final VS const (MOST ASKED)
========================================================

"What is the difference between final and const in Dart? Give an
example that is allowed with final but not with const."

Your answer:


========================================================
Q6. WHY const HELPS (MOST ASKED)
========================================================

"Why does const improve performance in Flutter? What exactly
does the framework skip?"

Your answer:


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

Your prediction:

Why:

(Run it after you answer, in your separate app, and compare.)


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
