/*
========================================================
   FLUTTER — DAY 03: THE STATEFULWIDGET LIFECYCLE
   (STATELESS VS STATEFUL, LIFECYCLE METHODS, setState,
    HOT RELOAD VS HOT RESTART)
========================================================

Rules:
- Answer from memory, without looking at the lesson.
- Each answer is 2 to 4 sentences, in your own words.
- If you blank, write "blank". That tells me what to re-teach.
- Lead with the answer in your first sentence.
- After checking, mark each answer: solid / shaky / missed.
- About 35 minutes in total.

Most asked in interviews: Q2, Q3, Q4, Q7.

========================================================
Q1. STATELESS VS STATEFUL
========================================================

"When do you use a StatelessWidget and when a StatefulWidget?"

Your answer:
I use a StatelessWidget when the widget doesn't own any mutable state. Its UI depends only on the constructor arguments and inherited data like Theme, so it's fully described 
by its inputs. Things like a user card, a label or an icon button. It can still rebuild when its parent passes new data, but it can't trigger its own rebuild.

I use a StatefulWidget when the widget owns local state that changes over time and the UI must react to it, like a counter, a selected radio or dropdown value, a form field, 
or an animation. The widget itself is immutable and gets recreated often, but the State object persists, so the data survives rebuilds. I update it with setState, which marks 
the widget dirty and schedules a rebuild.

Stateful widgets also give me lifecycle hooks: initState for one-time setup, didUpdateWidget when the parent changes my config, and dispose to clean up controllers and 
subscriptions.

Rule of thumb: default to stateless, go stateful only for local, ephemeral state. Once state has to be shared across screens, I move it into a state management solution 
instead of setState


========================================================
Q2. THE LIFECYCLE, IN ORDER (MOST ASKED)
========================================================

"Walk through the lifecycle of a StatefulWidget, from creation to
removal, in order. Say what each method is for."

Your answer:
A StatefulWidget's lifecycle runs in this order:

createState(): called once when Flutter mounts the element. It returns the State object.
initState(): called once. This is for one-time setup: creating controllers, subscribing to streams, triggering the first API call. I call super.initState() first. I can't use 
inherited context like Theme.of(context) here.
didChangeDependencies(): called right after initState, and again whenever an InheritedWidget I depend on changes (Theme, MediaQuery, Provider). This is the right place for 
context-dependent setup.
build(): runs after those, and again on every setState, parent rebuild or dependency change. It must be pure and fast, with no side effects.
didUpdateWidget(oldWidget): called when the parent rebuilds with a new configuration but Flutter reuses the same State. I compare oldWidget with widget and react. For example, 
if userId changes, I refetch.
deactivate(): called when the State is removed from the tree. It might be reinserted in the same frame, for example when moved with a GlobalKey.
dispose(): called when the State is permanently removed. I release controllers, timers and subscriptions, then call super.dispose() last.

One important detail: after dispose, mounted is false, so after any await I check if (!mounted) return; before calling setState or using context.


========================================================
Q3. initState VS didChangeDependencies (MOST ASKED)
========================================================

"What is the difference between initState and
didChangeDependencies? Why does Theme.of(context) fail in
initState?"

Your answer:
initState runs exactly once, when the State object is created. I use it for one-time setup that doesn't depend on inherited widgets: creating controllers, subscribing to 
streams, kicking off an initial call.

didChangeDependencies runs right after initState on the first build, and then again every time an InheritedWidget I've depended on changes, like Theme, MediaQuery or 
Localizations.

Theme.of(context) fails in initState because it isn't just a lookup. Internally it calls dependOnInheritedWidgetOfExactType, which walks up the tree and registers this 
element as a listener, so Flutter rebuilds it when the Theme changes. Flutter forbids that in initState, and throws an assertion error in debug mode. initState runs only 
once, so it could never respond to a later change, and the dependency would silently go stale.

So the rule is: anything that reads inherited data and must react to its changes goes in didChangeDependencies or build. Anything one-time and independent of inherited data 
goes in initState. If I need both, I can guard with a flag in didChangeDependencies so the one-time part runs once


========================================================
Q4. WHAT setState REALLY DOES (MOST ASKED)
========================================================

"What does setState actually do, and why does changing a variable
without it not update the screen?"

Your answer:
setState does three things. First, it runs the callback I pass synchronously, so the variable updates immediately. Second, it marks that State's element as dirty, and the 
framework adds it to the BuildOwner's dirty list. Third, it schedules a frame, and on the next frame Flutter calls build for every dirty element, so the UI reflects the new 
values.

If I change a variable without setState, the value does change in memory, but nothing tells the framework the element is dirty. No frame is scheduled for it, build doesn't 
run, and the screen stays stale. setState doesn't store the data. It only notifies the framework that the data changed.

A few rules: the callback must be synchronous, and Flutter asserts in debug if it returns a Future. So I do async work first, then call setState with just the assignment. 
I never call it inside build, because that would mark the element dirty mid-build and risk a loop. And after any await I check if (!mounted) return;, since calling it after 
dispose throws. Multiple setState calls in one frame are batched into a single rebuild, and only that widget's subtree rebuilds, so I keep stateful widgets small


========================================================
Q5. PREDICT THE PRINT ORDER
========================================================

class Child extends StatefulWidget {
  const Child({super.key, required this.n});
  final int n;
  @override
  State<Child> createState() => _ChildState();
}

class _ChildState extends State<Child> {
  @override
  void initState() {
    super.initState();
    print('initState');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    print('didChangeDependencies');
  }

  @override
  void didUpdateWidget(Child oldWidget) {
    super.didUpdateWidget(oldWidget);
    print('didUpdateWidget');
  }

  @override
  Widget build(BuildContext context) {
    print('build');
    return Text('${widget.n}');
  }

  @override
  void dispose() {
    print('dispose');
    super.dispose();
  }
}

A parent shows Child(n: 1). Write what prints for each event:
a) Child appears for the first time.
b) The parent rebuilds and now passes n: 2.
c) The parent removes Child from the tree.

answer: "(a) First appearance: initState, then didChangeDependencies, then build. Flutter creates the State, initializes it once, wires up dependencies, then builds.

(b) Parent rebuilds with n: 2: didUpdateWidget, then build. The widget type and key are the same, so Flutter reuses the existing State, hands it the new widget config, and 
rebuilds. initState doesn't run again, and didChangeDependencies doesn't either, since no inherited dependency changed.

(c) Parent removes Child: dispose. The framework calls deactivate first, but since only dispose has a print, that's all that shows up. The State is gone for good.


========================================================
Q6. FIND THE BUG
========================================================

class _TimerPageState extends State<TimerPage> {
  int seconds = 0;

  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => seconds++);
    });
  }

  @override
  Widget build(BuildContext context) => Text('$seconds');
}

"What goes wrong when the user leaves this screen, and what is
the fix?"

Your answer:
The bug is that the Timer.periodic is created in initState but never cancelled. When the user leaves the screen, the State is disposed, but the timer keeps firing every 
second. On the next tick it calls setState on a disposed State, which throws setState() called after dispose(). It's also a memory leak, because the running timer holds a 
reference to the State so it can't be garbage collected, and every visit to the screen adds another zombie timer.

The fix is to store the timer in a field, Timer? _timer, assign it in initState, and call _timer?.cancel() in dispose, before super.dispose(). That addresses the root cause. 
A mounted check is only a safety net for things I can't cancel, like a one-off await on a network call. It shouldn't replace proper cleanup.
the fixed code:
class _TimerPageState extends State<TimerPage> {
  int seconds = 0;
  Timer? _timer; // keep a reference

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // stop the timer first
    super.dispose();  // super.dispose() last
  }

  @override
  Widget build(BuildContext context) => Text('$seconds');
}


========================================================
Q7. HOT RELOAD AND initState (MOST ASKED)
========================================================

"You change the code inside initState and hot reload, but nothing
changes. Why, and what do you do? What is the difference between
hot reload, hot restart, and a full restart?"

Your answer:

Hot reload injects the updated source into the running Dart VM, which works because debug mode uses JIT. It then marks the widget tree dirty and rebuilds it, so changes in 
build show up instantly. Crucially, it preserves existing State objects. Since my screen's State was already created, initState doesn't run again, so my change inside it has 
no visible effect.

The fix is a hot restart. It restarts the Dart code from main(), destroys all app state including globals and statics, and re-runs initState. It's faster than a full rebuild 
because it doesn't recompile native code.

A full restart, meaning stopping the app and running it again, recompiles and reinstalls the native app. I need it after changing native code, adding or updating plugins, or 
editing AndroidManifest.xml, Info.plist or Gradle files.

Rule of thumb: UI changes in build use hot reload. Changes to initState, main(), globals or static initializers use hot restart. Native, plugin or manifest changes use a full 
restart


========================================================
RECALL PLAN (out loud, cover the page)
========================================================

Tomorrow, in 3 days, in a week:
1. The lifecycle order, creation to removal.
2. initState vs didChangeDependencies vs didUpdateWidget.
3. What does setState do, and when must you not call it?
4. Hot reload vs hot restart vs full restart.
5. (Day 2) Why does State survive a rebuild, and when is it lost?
*/
