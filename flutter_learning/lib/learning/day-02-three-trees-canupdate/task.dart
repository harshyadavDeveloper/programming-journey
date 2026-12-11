/*
========================================================
   FLUTTER — DAY 02: THE THREE TREES AND canUpdate
   (DEEP VERSION)
========================================================

Rules:
- FIRST write 8 to 10 rough lines from memory about the lesson
  (messy is fine, but include the WHY of each idea).
- Then answer Q1 to Q7 from memory. Check against the lesson after.
- Q2, Q6 and Q7 involve code. Q6 is runnable in your separate
  Flutter app: write your prediction BEFORE running.
- Answer as if an interviewer will cross-question every sentence.
- After checking, mark each answer: solid / shaky / missed.

Most asked in interviews: Q1, Q3, Q4, Q5.

========================================================
STEP 0. DAY 1 RECALL (cover the page, one line each)
========================================================

a) Why does Flutter draw its own pixels, and what does it cost?
b) Name the three layers and what each does.
c) main() vs runApp(): what does each do, and what starts the
   Dart VM?

Your answers:


========================================================
Q1. THE THREE TREES AND WHY (MOST ASKED)
========================================================

"What are the Widget tree, the Element tree and the RenderObject
tree? For each: what is it, how long does it live, how expensive
is it, and what does it hold? Why does Flutter need three trees
instead of one? Why must a Widget be immutable?"

Then:
a) Explain the three trees with the house analogy from the lesson,
   AND extend it yourself: what is the State in the analogy, and
   what is a key?
b) Interviewer: "If Flutter recreates widgets on every build, isn't
   that slow?" Answer in 60 seconds.

Your answer:
- Flutter has three trees, and each one has a different job. The Widget tree is an immutable description of the UI. It holds only configuration, meaning final fields, 
it lives for a very short time because it's recreated on every build, and it's very cheap to create. The Element tree is the live instance of a widget at a specific 
position. It holds the current widget, the State object, the BuildContext, and links to its parent and children. Elements are long-lived and reused across rebuilds, 
and they cost low to moderate. The RenderObject tree does the real work of layout, painting, and hit testing. It holds size, position, constraints, and paint logic. 
RenderObjects are long-lived and updated in place rather than recreated, and they're the expensive part. So the cheap layer, widgets, changes constantly, while the 
expensive layers, elements and render objects, are reused wherever possible.

- Widget = a blueprint page (paper, reprinted any time).
- Element = the site manager for one plot: holds the current blueprint and keeps a notebook (the `State`).
- RenderObject = the actual building (expensive, adjusted instead of demolished).
- New blueprint, same kind of building: adjust it, keep the notebook. Different kind: demolish, build new, notebook thrown away.
- Key = the flat number on each plan. Without it, managers are matched to plans by position, so when flat 1 is removed, manager 1's notes about tenant 1 get attached 
to flat 2.

- No, because widgets are not the expensive part. A widget is a tiny immutable object holding configuration, so creating thousands of them is cheap. The costly work, 
layout and painting, is done by RenderObjects, and those are not recreated. When a rebuild happens, Flutter walks the Element tree and compares each new widget to 
the old one using canUpdate, which checks the runtime type and key. If they match, the Element is reused and the RenderObject is only updated if its properties changed. 
So the cheap layer is rebuilt constantly, and the expensive layer is only touched when needed. We can reduce the work further with const widgets, which Flutter can 
skip entirely, and by keeping setState scoped to small subtrees.


========================================================
Q2. DRAW THE TREES
========================================================

class Greeting extends StatelessWidget {
  const Greeting({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Text('Hi'),
          SizedBox(height: 4),
        ],
      ),
    );
  }
}

a) Write the Element tree for Greeting (use the Element class
   names where you can: StatelessElement, SingleChildRender
   ObjectElement, ...).
b) Write the RenderObject tree for Greeting.
c) Which nodes exist in the Element tree but NOT in the
   RenderObject tree, and why?
d) Which widgets in this code create a RenderObject, and which
   only compose other widgets?

Your answer:
a: StatelessElement (Greeting)
 └─ SingleChildRenderObjectElement (Padding)
     └─ MultiChildRenderObjectElement (Column)
         ├─ StatelessElement (Text)
         │   └─ MultiChildRenderObjectElement (RichText)
         └─ SingleChildRenderObjectElement (SizedBox)
b: RenderPadding
 └─ RenderFlex
     ├─ RenderParagraph
     └─ RenderConstrainedBox

- Greeting (StatelessElement) and Text (StatelessElement). They only compose other widgets, so they have nothing to lay out or paint. They still need Elements 
because every widget in the tree gets one.

- Create one: Padding, Column, SizedBox, and RichText (inside Text).
Only compose: Greeting and Text


========================================================
Q3. canUpdate AND updateChild (MOST ASKED)
========================================================

"Write Widget.canUpdate from memory and explain every part of it."

Then:
a) When Flutter rebuilds, Element.updateChild decides what to do
   with each child. List the four outcomes and say exactly when
   each one happens.
b) When the Element is reused, what happens to a StatelessElement,
   to a StatefulElement, and to a RenderObjectElement? (What does
   each one do with the new widget?)
c) Why does a RenderObject property setter (like padding) compare
   the old and new value before doing anything?

Your answer:

static bool canUpdate(Widget oldWidget, Widget newWidget){
  return oldWidget.runtimeType == newWidget.runtimeType && oldWidget.key && newWidget.key;
}


========================================================
Q4. WHY STATE SURVIVES A REBUILD (MOST ASKED)
========================================================

"Explain, step by step, why a State object survives when its
parent rebuilds."

Then:
a) Where is the State object stored, and who creates it?
b) After the parent rebuilds with new configuration, what does
   `widget` inside the State point to, and why?
c) Name two situations where the State is lost, and say which rule
   causes each.

Your answer:


========================================================
Q5. KEYS IN A LIST (MOST ASKED)
========================================================

A Column has 3 stateful rows, each keeps its own `bool checked`
inside its State. The user ticks row 2, then you remove row 1 from
the list. Row 3 now looks ticked instead of row 2, even though your
data is correct.

a) Explain exactly why, matching old Elements to new widgets by
   position and type.
b) Now give each row a ValueKey(item.id). Walk through what
   Flutter matches this time, and where each State ends up.
c) When is a key NOT needed? Why is it not needed for a Column
   whose children never change order?
d) Name the four kinds of keys and one use for each (just a first
   guess is fine, we go deeper on Day 5).

Your answer:


========================================================
Q6. PREDICT THE OUTPUT — SWAPPING WIDGETS
========================================================

Paste into your separate app. Write your prediction first.

import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: SwapDemo()));

class SwapDemo extends StatefulWidget {
  const SwapDemo({super.key});
  @override
  State<SwapDemo> createState() => _SwapDemoState();
}

class _SwapDemoState extends State<SwapDemo> {
  bool first = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            first
                ? const Counter(label: 'A')
                : const Counter(label: 'B'),
            ElevatedButton(
              onPressed: () => setState(() => first = !first),
              child: const Text('swap'),
            ),
          ],
        ),
      ),
    );
  }
}

class Counter extends StatefulWidget {
  const Counter({super.key, required this.label});
  final String label;
  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => setState(() => count++),
      child: Text('${widget.label}: $count'),
    );
  }
}

Steps: tap the counter 3 times, then tap "swap".
a) What does the counter show after the swap, and why?
b) Add keys: const Counter(key: ValueKey('A'), label: 'A') and
   const Counter(key: ValueKey('B'), label: 'B'). Repeat the
   steps. What changes, and why?
c) Remove the keys again and change the else-branch to
   `const SizedBox()`. Tap 3 times, swap, swap back. What does
   the counter show, and why?

Your prediction:

Actual output:

Why (use canUpdate, Element, State):


========================================================
Q7. BUILDCONTEXT
========================================================

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          child: const Text('open'),
        ),
      ),
      drawer: const Drawer(),
    );
  }
}

a) Tapping the button throws an error. Explain exactly why, using
   Elements and the direction in which `of(context)` searches.
b) Give two ways to fix it.
c) What is BuildContext really, and how does Theme.of(context)
   find the Theme? (Do you think it loops up the tree one parent
   at a time?)

Your answer:


========================================================
RECALL PLAN (out loud, cover the page)
========================================================

Tomorrow, in 3 days, in a week:
1. Widget vs Element vs RenderObject: what, lifetime, cost?
2. What are the four outcomes of updateChild?
3. Why does State survive a rebuild, and when is it lost?
4. Why does a list without keys misplace State?
5. Why can't Scaffold.of(context) find a Scaffold created in the
   same build method?
*/
