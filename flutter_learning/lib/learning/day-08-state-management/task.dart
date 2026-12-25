/*
========================================================
   FLUTTER — DAY 08: STATE MANAGEMENT
   (WHY IT EXISTS, InheritedWidget, Provider, Riverpod,
    Bloc, WHEN TO USE WHICH)
========================================================

Rules:
- Answer from memory, without looking at the lesson.
- Each answer is 2 to 4 sentences, in your own words.
- If you blank, write "blank". That tells me what to re-teach.
- Lead with the answer in your first sentence.
- After checking, mark each answer: solid / shaky / missed.
- Q1 to Q7 are the core set (about 40 minutes).
- The BONUS questions are optional.

Most asked in interviews: Q1, Q2, Q3, Q5.

========================================================
Q1. WHY STATE MANAGEMENT EXISTS (MOST ASKED)
========================================================

"Why do we need state management in Flutter? What is the
difference between ephemeral state and app state?"

Your answer:
Flutter is declarative, so the UI is a function of state: UI = f(state). When state changes, Flutter rebuilds the widgets that depend on it. The question is where 
that state lives and how changes reach the right widgets.

Ephemeral state is local to a single widget, like the selected tab, a text field's content, or an animation's progress. setState is perfect for it, because nobody 
else needs it. App state is shared across many widgets or screens, or must outlive a screen, like the logged-in user, the cart, or the theme.

The first way to share state is lifting it up to the nearest common ancestor and passing it down through constructors, with callbacks to change it. That works until 
the widgets are far apart. Then you pass data through many layers that don't need it, which is prop drilling, and the code becomes brittle.

State management solves this by making shared state available to any widget below a point in the tree and rebuilding only the widgets that depend on it. It also 
separates business logic from UI, which makes it easier to test.

My rule: use setState for ephemeral state, and reach for a solution like Provider, Bloc or Riverpod once state is shared, must survive navigation, or contains logic 
I want to test


========================================================
Q2. InheritedWidget (MOST ASKED)
========================================================

"What is an InheritedWidget, and how does it make dependent
widgets rebuild? Why is it rarely used directly?"

Your answer:
An InheritedWidget is a widget that sits high in the tree and shares data with all its descendants. Any descendant can read it with of(context), which calls 
dependOnInheritedWidgetOfExactType. That does two things: it finds the nearest ancestor of that type through a type-keyed map each Element keeps, so lookup is 
constant time, and it registers the caller as a dependent.

When the InheritedWidget is replaced by a new instance with new data, Flutter calls updateShouldNotify(oldWidget). If it returns true, only the registered dependents 
are rebuilt, not the whole subtree. Theme.of and MediaQuery.of work exactly this way.

It's rarely used directly because a widget is immutable, so it can't change its own data. You need a StatefulWidget above it to hold the state and recreate the 
InheritedWidget, plus a static of method and updateShouldNotify. That's a lot of boilerplate, there's no built-in lifecycle or disposal, and every dependent rebuilds 
on any change. So in practice we use Provider, which wraps InheritedWidget, or Bloc and Riverpod built on similar ideas


========================================================
Q3. HOW PROVIDER WORKS (MOST ASKED)
========================================================

"How does Provider work with ChangeNotifier? What is the
difference between context.watch, context.read, and
context.select?"

Your answer:
In Provider, a ChangeNotifier holds the state and the logic that changes it. When something changes, it calls notifyListeners(). A ChangeNotifierProvider places it in 
the tree using an InheritedWidget underneath, creates it once with create:, and disposes it for me.

When notifyListeners() fires, the provider marks the inherited widget as changed, and only the widgets that depend on it are rebuilt.

The three accessors differ in subscription. context.watch<T>() gets the notifier and subscribes, so the widget whose build calls it rebuilds on every notification. 
It belongs only in build. context.read<T>() gets the notifier without subscribing, so there is no rebuild. I use it in callbacks like onPressed, or initState, to 
call methods. context.select is a narrower watch: it subscribes but rebuilds only when the selected value changes, compared with ==, so I select simple values like 
.length rather than a list.

Two gotchas: forgetting notifyListeners() leaves the UI stale, and using read in build means the widget never updates

========================================================
Q4. Consumer AND REBUILD SCOPE
========================================================

"What does Consumer do, and how do you stop a large part of the
screen from rebuilding when a notifier changes?"

Your answer:
Consumer is the widget form of context.watch. It subscribes to the notifier and rebuilds only its own builder when notifyListeners() fires. That matters because 
context.watch called high in a build method rebuilds the entire widget, including every child that isn't const.

To stop a large part of the screen from rebuilding, I do four things. First, I place the Consumer as low as possible, wrapping only the small widget that needs the 
data. Second, I use the Consumer's child parameter for any expensive subtree that doesn't depend on the data: it's built once and passed into the builder, so it isn't 
recreated. Third, I use Selector or context.select so the widget rebuilds only when the specific value it shows changes, selecting simple values like .length. Fourth, 
I use const widgets, which Flutter skips on rebuild because they're the identical instance


========================================================
Q5. PROVIDER VS RIVERPOD VS BLOC (MOST ASKED)
========================================================

"What are the main differences between Provider, Riverpod, and
Bloc, and how do you choose?"

Your answer:
All three solve the same core problem: exposing state to the widget tree and rebuilding only what changed. The real difference is how much structure and safety each gives 
you.

Provider is the lightest. It's a wrapper around InheritedWidget that makes dependency injection and listening simple, usually with ChangeNotifier. It's quick to learn and 
fine for small apps. The downside is that it depends on the widget tree and BuildContext, a missing provider shows up as a runtime error rather than at compile time, and 
nothing enforces how state changes, so large codebases can get messy.

Riverpod comes from the same author as Provider and fixes those weaknesses. Providers are declared globally but live in a container, not the widget tree, so you can read them 
without context. You get compile-time safety, easier overriding in tests, and good support for async data and combining providers. The trade-offs are a larger API to learn, 
and some teams find the provider types and code generation add complexity.

Bloc is the most structured. State changes only flow through events, or methods in Cubit, into states, so the data flow is one-way and predictable. That makes it very testable 
and traceable, and it scales well across big teams because everyone follows the same pattern. The cost is boilerplate, and it can feel heavy for simple screens.

How I choose: for a small app or prototype, Provider or Cubit is enough. For a mid-sized app with lots of async and shared state, I'd lean towards Riverpod. For a large app 
with many developers, strict architecture, or heavy testing needs, Bloc's enforced structure pays off. In my own work I've used Bloc on my bizzmirth and salcete pharma app 
because scaling and testing was focus and discussion topic around the team, but I'd pick differently if the constraints changed


========================================================
Q6. watch VS read: FIND THE BUGS
========================================================

class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final counter = context.read<CounterModel>();
    return Column(
      children: [
        Text('${counter.value}'),
        ElevatedButton(
          onPressed: () => context.watch<CounterModel>().increment(),
          child: const Text('+'),
        ),
      ],
    );
  }
}

"There are two bugs in how the counter is accessed. What goes
wrong with each, and what is the fix?"

Your answer:
There are two bugs, and they are swapped.

Bug 1: context.read inside build. read gets the model without subscribing, so the widget never rebuilds when notifyListeners() fires. The text shows the initial value 
and stays stale. The fix is context.watch<CounterModel>() in build, or better, context.select((CounterModel c) => c.value) so it rebuilds only when the value changes.

Bug 2: context.watch inside onPressed. watch is only valid during build, because it subscribes the widget to rebuilds. In a callback it runs outside the build, so 
Provider throws an assertion error on tap. The fix is context.read<CounterModel>().increment(), since a callback only needs to call a method once


========================================================
Q7. LIFTING STATE UP
========================================================

"What does 'lifting state up' mean, and what problem appears when
the widgets that need the state are far apart in the tree?"

Your answer:
Lifting state up means moving state from the individual widgets into their nearest common ancestor, so they share a single source of truth. For example, if widgets 
A and B both need a counter, and each keeps its own, they go out of sync. So I move the counter into their parent. The parent passes the value down through 
constructors, and passes callbacks down so the children can ask it to change the value. Data flows down, events flow up.

That works well when the widgets are close together. The problem appears when they are far apart. The state has to live in a distant ancestor, and the value and 
callbacks are passed through many intermediate widgets that don't use them. This is prop drilling. It makes the code brittle: every widget on the path needs extra 
parameters, adding or changing one field means editing all of them, those widgets are harder to reuse and test, and because the owner calls setState, a large subtree 
can rebuild unnecessarily.

That's exactly why we use state management like Provider or Bloc: it makes the state available to any widget below a point in the tree, so distant widgets read it 
directly and only the dependents rebuild.


========================================================
BONUS (OPTIONAL)
========================================================

B1. "What is the difference between Cubit and Bloc?"

Your answer:


B2. "What is a provider in Riverpod, and what is the difference
    between ref.watch and ref.read?"

Your answer:


B3. "You start a new app tomorrow. Which state management do you
    pick, and how do you justify it to your team?"

Your answer:


========================================================
RECALL PLAN (out loud, cover the page)
========================================================

Tomorrow, in 3 days, in a week:
1. Ephemeral state vs app state, and what InheritedWidget does.
2. watch vs read vs select.
3. Provider vs Riverpod vs Bloc: one strength of each.
4. (Day 7) go vs push in go_router.
5. (Day 6) Why not create the Future in build?
*/
