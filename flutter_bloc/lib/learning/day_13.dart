/*
========================================================
   FLUTTER BLOC — DAY 13: read / watch / select / BlocSelector
========================================================

Lesson: context.read, context.watch, context.select,
        BlocBuilder, BlocSelector

Topics:
- What each one subscribes to
- Where each is allowed
- What rebuilds (the whole widget vs only a builder)
- buildWhen only filters state-triggered rebuilds
- Selecting simple values, not lists

IMPORTANT:
- Everything in this file is predict-and-explain. Write
  code answers inside the answer comments.
*/

/*
========================================================
Q1. UMBRELLA THEORY — read vs watch vs select
========================================================

Explain this as if answering an interview question:
"What is the difference between context.read, context.watch
and context.select, and how do BlocBuilder and BlocSelector
relate to them?"

Cover these points:
- Which of them subscribe to state changes, and which do not?
- What does each rebuild when the state changes: the whole
  widget or only a builder?
- Where is each one allowed (build, callbacks, initState)?
- What does buildWhen filter, and what does it NOT filter?
- Why is selecting a List risky, and what would you select
  instead?

Your answer:
These are three ways to access a bloc from the tree, and the difference is subscription and rebuild scope.

context.read gets the bloc without subscribing. The widget is never rebuilt by it, so I use it to send events, like context.read<LoginBloc>().add(...), in callbacks 
such as onPressed. It's also safe in initState.

context.watch gets the bloc and subscribes to every state change. It rebuilds the entire widget whose build calls it. It belongs only in build, never in callbacks or 
initState.

context.select is a narrower watch. It subscribes too, but only rebuilds when the selected value changes, compared with ==. It also belongs only in build.

For the widget forms, BlocBuilder subscribes and rebuilds only its own builder, which is why it is good for limiting rebuild scope. buildWhen lets it skip rebuilds, 
but it filters only the rebuild, not the state flow or the listeners. The bloc still emits every state, and listenWhen is what controls listeners. BlocSelector is the 
widget form of context.select: it rebuilds only its builder, and only when the selected value changes.

Selecting a List is risky because == on lists compares identity, not contents. If the bloc mutates and re-emits the same list, nothing looks changed and the UI goes 
stale. If it emits a new list each time, it always looks changed and you rebuild unnecessarily, even when the contents are the same. So I select a simple value like 
.length or .isEmpty, or use immutable lists with Equatable and value equality

*/

/*
========================================================
Q2. OUTPUT PREDICTION — A NEW SCREEN
========================================================

  class ProfileScreen extends StatelessWidget {
    Widget build(BuildContext context) {
      print('screen');
      final name = context.select((ProfileCubit c) => c.state.name);
      return Column(children: [
        Text(name),
        BlocBuilder<ProfileCubit, ProfileState>(
          buildWhen: (prev, curr) => prev.age != curr.age,
          builder: (context, state) {
            print('A');
            return Text('${state.age}');
          },
        ),
      ]);
    }
  }

Scenario: the screen opens. The user changes the name twice
(two different values), then changes the age three times
(three different values).
*/
/*
Questions:
- How many times is 'screen' printed? How many times 'A'?
  Show your count for each.
- If select is replaced with
  final name = context.watch<ProfileCubit>().state.name;
  what are the two counts now?
- Describe one change that brings 'A' down to 4 while
  keeping the name text up to date.

Your answer:
The screen uses context.select on name, so its build reruns only when the name changes. The BlocBuilder has buildWhen on age, so it reruns only when the age changes. 
But when the screen rebuilds, it creates a new BlocBuilder and its builder runs too, because buildWhen only filters state-driven rebuilds, not parent rebuilds.

With select: screen prints 3 times (open and two name changes), and A prints 6 times (open, two parent rebuilds from the name changes, and three age changes).

With watch, the screen subscribes to every state, so it rebuilds on all five changes: screen prints 6 times, and A still prints 6.

To bring A down to 4, I move the name into a BlocSelector so the screen's own build no longer depends on state. Then name changes rebuild only that Text, the parent 
never rebuilds, and A prints only on open and the three age changes.

*/

/*
========================================================
Q3. DEBUGGING — THREE BUGS
========================================================

(a)
  ElevatedButton(
    onPressed: () {
      final count = context.watch<CounterCubit>().state.counter;
      print(count);
    },
    child: Text('Print'),
  )

(b)
  Widget build(BuildContext context) {
    final count = context.read<CounterCubit>().state.counter;
    return Text('$count');
  }

(c) A handler emits
    state.copyWith(
      favouriteItemList: List.from(favouriteList),
      tempFavouriteItemList: List.from(tempFavouriteList),
    )
    where only the CONTENT of tempFavouriteList changed. A
    widget shows the number of favourites:
      final list = context.select(
          (FavouriteAppBloc b) => b.state.favouriteItemList);
      return Text('${list.length}');
*/
/*
Questions:
- (a) What goes wrong, and why? Give the fix.
- (b) What does the user see after the counter changes,
  and why? Give the fix.
- (c) Does this widget rebuild when only the selection
  changes? Why? Give the one-line fix.
- What single rule from Q1 would have prevented (a) and
  (b)?

Your answer:
(a) context.watch is only valid during build, because it subscribes the widget to rebuilds. Inside onPressed it runs outside the build, so it throws an assertion 
error. Fix: use context.read<CounterCubit>().state.counter, since a callback only needs the current value once.

(b) context.read doesn't subscribe, so build runs once and the text keeps showing the initial count forever, even as the state changes. Fix: use 
context.watch<CounterCubit>().state.counter, or better, context.select((CounterCubit c) => c.state.counter) to rebuild only when the counter changes.

(c) Yes, it rebuilds, unnecessarily. select compares with ==, and List.from(...) creates a new list each emission, and lists compare by identity, so it always looks 
changed. One-line fix: select the value you actually display, not the list.

The rule from Q1: read is for callbacks and sending events, watch and select are for build. Use read to act, watch or select to display. That rule prevents both (a) 
and (b). For (c), the extra rule is: select a simple value like .length, not a List.

*/

/*
========================================================
Q4. CHOOSE THE TOOL, THEN WRITE ONE
========================================================

Choose read, watch, select, BlocBuilder or BlocSelector for
each case and justify it in one sentence:

  (a) An onPressed that sends an event to the Bloc.
  (b) A Text showing the counter, inside a small widget of
      its own.
  (c) A huge screen with many unrelated widgets, where one
      small badge needs state.unreadCount.
  (d) Fetching data once when the screen opens.
  (e) The AppBar delete icon that appears only when
      state.tempFavouriteItemList is not empty (Day 05 Q2).

Then write (as code, in the answer comment) case (e) using
BlocSelector, with the delete icon visible only when the
selected value is true.

Your answer:
(a) read. Sending an event is a one-time action in a callback, so no subscription is needed.

(b) BlocBuilder. It's a small widget showing the whole counter, so BlocBuilder rebuilds only that text and is the simplest. watch or BlocSelector would also work, 
since there's nothing to narrow.

(c) BlocSelector. Only the badge depends on unreadCount, so selecting that one value stops the huge screen from rebuilding on other changes.

(d) read. Fetching once needs no subscription, and I'd trigger it when the bloc is created or in initState, not in build.

(e) BlocSelector with a bool. The icon depends only on "is the list not empty", so selecting isNotEmpty rebuilds the AppBar action only when that flips, and not on 
every content change. This also avoids the List-identity problem from Q3.

AppBar(
  actions: [
    BlocSelector<FavouriteAppBloc, FavouriteAppState, bool>(
      selector: (state) => state.tempFavouriteItemList.isNotEmpty,
      builder: (context, hasSelection) {
        if (!hasSelection) return const SizedBox.shrink();
        return IconButton(
          icon: const Icon(Icons.delete),
          onPressed: () => context.read<FavouriteAppBloc>().add(DeleteItem()),
        );
      },
    ),
  ],
)

*/

void main() {}

/*
========================================================
                  END OF DAY 13
========================================================
*/
