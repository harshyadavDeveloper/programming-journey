/*
========================================================
   FLUTTER — DAY 02: HOW FLUTTER UPDATES THE UI
   (THE THREE TREES, STATE, KEYS, BUILDCONTEXT)
========================================================

Rules:
- Answer from memory, without looking at the lesson.
- Each answer is 2 to 4 sentences, in your own words.
- If you blank, write "blank". That tells me what to re-teach.
- After checking, mark each answer: solid / shaky / missed.
- About 30 minutes in total.

Most asked in interviews: all six.

========================================================
Q1. THE THREE TREES, IN YOUR OWN ANALOGY
========================================================

"Explain the three trees (Widget, Element, RenderObject) using an
analogy of YOUR OWN, not the house."

Your answer:

A new analogy: the restaurant
Widget = the order slip. The waiter writes a fresh one every time the customer changes anything. It's paper, cheap, and thrown away after use.
Element = the head waiter for that table. They stay at the table all evening. They read each new slip, compare it with the previous one, and only pass on what changed. 
They also keep a notebook about the table (the State), such as "this guest is allergic to nuts".
RenderObject = the kitchen. It does the real, expensive work of cooking (layout and painting). You never rebuild the kitchen for each order. You just tell it what 
to adjust.
Key = the table number. If tables get shuffled, the head waiter follows the table number, not the position, so each notebook stays with the right table.

To put a UI on the screen, Flutter manages three trees, and each has its own role. Let me explain with a restaurant. The Widget tree is the order slip. It's an 
immutable description of what the UI should look like, so it's cheap and short-lived, and Flutter can recreate it on every build. The Element tree is the head waiter 
for each table. It's the live instance of a widget at a position, it holds the State like a notebook, and it's the bridge between the other two: on every rebuild it 
compares the new slip with the old one using the widget's type and key. If they match, it keeps itself, updates its widget, and tells the kitchen only what changed. 
If they don't, it discards itself and its state and creates a new one. It's long-lived and moderately costly. The RenderObject tree is the kitchen. It does the real 
work of layout, painting and hit testing, so it's expensive and long-lived, and we adjust it rather than rebuild it.

Why three trees? Because each layer changes at a different speed. Widgets change constantly, but layout and painting are costly and rarely need to restart. With only 
one tree, you would either rebuild expensive objects every time, or make the description itself mutable and lose the cheap, safe throw-away model. With two trees, 
say widgets and render objects, there's nowhere to hold state or to diff old against new, so you'd have to rebuild the render objects or track changes by hand. 
The Element tree is exactly the middle layer that does the diffing and keeps state. Four or more trees wouldn't add anything, since there's no extra job left to 
separate. So three is the minimum that gives you a cheap description, a stable manager, and an expensive worker


========================================================
Q2. WHEN DOES FLUTTER REUSE AN ELEMENT?
========================================================

"What does Flutter check to decide whether to reuse an element
or replace it?"

Your answer:
When a parent rebuilds, Flutter compares the old widget and the new widget at the same position using Widget.canUpdate. It checks two things: the runtimeType and the 
key. Both must match. The logic is simply old.runtimeType == new.runtimeType && old.key == new.key.
If both match, the Element is reused. Flutter updates it with the new widget's configuration, keeps the State, and only updates the RenderObject if its properties 
actually changed. For example, going from Text('Hello') to Text('Welcome') has the same type and both keys null, so the Element stays and only the text is updated.
If either check fails, the Element is replaced. Flutter unmounts the old Element, which disposes the State and discards the RenderObject, then creates a fresh 
Element for the new widget. That's why keys matter: in a list of stateful widgets that get reordered or removed, matching by type alone would attach the wrong State 
to the wrong widget, and a key makes Flutter match by identity instead.


========================================================
Q3. WHY STATE SURVIVES
========================================================

"Why does State survive when a widget is rebuilt?"

Your answer:

State survives because it doesn't live in the widget. Widgets are immutable and recreated on every build, so they can't hold anything that needs to persist. The State 
object is owned by the StatefulElement, and Elements are long-lived.

When a parent rebuilds, Flutter creates a new widget and checks canUpdate: same runtimeType and same key. If it matches, the Element is reused. It simply points to 
the new widget, the State's widget property is updated, didUpdateWidget is called, and build() runs again on the same State object. initState is not called again, so 
fields like counters, controllers and animation state stay intact.

If the type or key differs, the Element is replaced. The old State is disposed, createState() runs for the new one, and everything starts fresh. That's why keys matter 
for reordered lists: they make Flutter match State to the right widget by identity instead of by position.


========================================================
Q4. THE LIST BUG
========================================================

"You delete the first item of a list of stateful rows, and a
checkmark jumps to the wrong row. Why does it happen, and what is
the fix?"

Your answer:

This happens because the rows are stateful and have no keys, so Flutter matches old and new children by position and type, not by identity. The checkmark isn't stored 
in the list data. It's stored in each row's State, which is owned by the Element at that position.
Say the list is A, B, C and A is checked. I delete A, so the new list is B, C. Flutter compares position by position. Position 1 was a row widget and is still a row 
widget, so canUpdate returns true, the Element is reused and the State, which has checked = true, stays. Only the widget's data changes, so the checkmark now appears 
on B. The last Element, at position 3, has no widget to match, so it's removed along with its State. The data shifted up, but the State didn't, so the checkmark 
appears on the wrong row.
The fix is to give each row a stable, unique key, such as ValueKey(item.id). With a key, canUpdate compares identity, so Flutter knows A's Element is the one that was 
removed, and B and C keep their own States. Two details matter: the key must be unique and stable, so use an ID, not the index (an index key brings back the same bug). 
And in a ListView.builder, set the key on the row widget you return from itemBuilder


========================================================
Q5. PREDICT: TOGGLING BETWEEN TWO COUNTERS
========================================================

"You toggle between Counter(label: 'A') and Counter(label: 'B')
(no keys, same position) after tapping the counter 3 times.
What does it show after the toggle, and why?"

Your prediction:

Why:

Experiment (run it only AFTER you answer, in your separate app):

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

Then try: add keys (const Counter(key: ValueKey('A'), label: 'A')
and the same for 'B'), or change the else-branch to
`const SizedBox()`. Did the result match what the lesson says?
Without keys, after tapping 3 times and toggling, it shows B: 3. The label changes but the count stays at 3.

The reason is that Flutter matches old and new widgets by position, type and key. Both are a Counter at the same position with null keys, so canUpdate returns true. 
The Element is reused, and the State stays attached to it. Flutter gives the Element the new widget, which has label 'B', and calls build again on the same State. 
The label comes from the widget, so it changes. The count comes from the State, so it survives. The widget changed, but the State didn't.

With ValueKey('A') and ValueKey('B'), the keys differ, so canUpdate returns false. The old Element and State are disposed, a new State is created with count = 0, and 
the toggle shows B: 0.

If the else-branch is SizedBox() instead of a Counter, the type differs, so canUpdate returns false. The Counter's Element and State are discarded and a new one is 
created each time, so toggling back shows A: 0

========================================================
Q6. THE SCAFFOLD.OF BUG
========================================================

"Why does Scaffold.of(context) fail when called in the same
build that creates the Scaffold?"

Your answer:
Scaffold.of(context) looks up the tree from the given context to find the nearest ancestor Scaffold. The problem is which context you pass.

The context in a build method belongs to the widget being built, so it sits above everything that build returns. If the same build method creates the Scaffold and 
calls Scaffold.of(context), that context is the Scaffold's parent, not a descendant. The Scaffold is below it, and of only searches ancestors, so it doesn't find one 
and throws. The fix is to get a context that sits below the Scaffold. Either wrap the caller in a Builder, or extract the button into its own widget, so its build gets 
a fresh context that is a descendant. for e.g: we can use a builder and then use its context to pass in the Scaffold.of(innerContext).

Q7. WHAT IS BUILDCONTEXT?
"What is BuildContext and why does Flutter use it?"

answer: BuildContext represents a widget's location in the tree. Under the hood it is an interface, and the object you actually get is the widget's Element. A widget 
itself is immutable and short-lived, and it doesn't know where it lives. The Element does, so the context is the handle that lets a widget ask questions about its 
position.

Flutter uses it mainly to look things up the tree. Theme.of(context), MediaQuery.of(context), Navigator.of(context) and context.read<Bloc>() all start at that element 
and walk up through its ancestors to find the nearest match, usually an InheritedWidget. It only ever searches ancestors, never descendants, which is why using the 
context from a build method to find something that same build creates fails.

It also lets Flutter track dependencies. When you read an inherited widget through the context, the element registers as a dependent, so it is rebuilt automatically 
when that data changes

Q8: CAN YOU AVOID CONTEXT?
"Is there any other way to get things done without BuildContext?"
(e.g. reaching a Navigator, a theme, or a bloc/service without it.
What do you give up?)
answer: Yes, you can avoid BuildContext, using a GlobalKey (like navigatorKey.currentState for navigation) or dependency injection / a service locator like GetIt.
The difference is that context gives location-based access, walking up the tree to the nearest provider, while globals give registered access to one central object 
from anywhere.
What you give up is scoping and automatic rebuilds. Context lets different subtrees have their own instances and rebuilds dependents when data changes. Globals 
don't.
So I use globals for app-wide singletons like an API client or router, and context for scoped, reactive state like theme or per-screen blocs."

Q.9: CONTEXT AFTER AN AWAIT
"Why can using context after an await cause a bug, and what is
the fix?"
answer: The bug is that an await suspends the function, and while it waits, the widget can be removed from the tree, for example if the user navigates back. When the 
function resumes, the BuildContext it holds belongs to an Element that is no longer mounted. Flutter does know it is unmounted, but the async code doesn't check. So 
Navigator.of(context) tries to look up an ancestor through a dead context and throws an error such as 'looking up a deactivated widget's ancestor is unsafe'. The same 
applies to setState after dispose.
The fix is to check that the widget is still mounted before touching the context

Q.10: HOW DOES THE LOOKUP WORK?
"How does Theme.of(context) or MediaQuery.of(context) find its
data? Which direction does it search, and why is it fast?"
answer: Theme.of(context) and MediaQuery.of(context) are built on InheritedWidget. Conceptually, the lookup goes up from the widget's Element to the nearest ancestor 
of that type.
It's fast because Flutter doesn't actually walk the tree. Each Element keeps a map of the inherited widgets above it, keyed by type, passed down from its parent. 
So the lookup is a constant-time map lookup.

Calling of(context) uses dependOnInheritedWidgetOfExactType, which also registers the calling Element as a dependent. When the InheritedWidget is rebuilt with new 
data, updateShouldNotify decides whether anything changed, and if so, only the registered dependents are rebuilt, not the whole subtree."

========================================================
RECALL PLAN (out loud, cover the page)
========================================================

Tomorrow, in 3 days, in a week:
1. Widget vs Element vs RenderObject: what, lifetime, cost?
2. What does Flutter check to reuse an element?
3. Why does State survive, and when is it lost?
4. Why does a list without keys misplace State?
5. Why does Scaffold.of(context) fail in the same build?
6. (Day 1) Why does Flutter draw its own pixels, and what are the
   three layers?
*/
