/*
========================================================
   FLUTTER BLOC — DAY 18: MOCK INTERVIEW
========================================================

Rules:
- Answer in your own words, as if speaking to an
  interviewer. Rapid-fire: 3 to 6 sentences each.
- Do not look at your old files.
- Write code as code, and answer every bullet.
- Give yourself about 40 minutes.
*/

/*
========================================================
PART A — RAPID FIRE
========================================================

Q1. Explain Bloc and its data flow. Why use it instead of
    setState?
    Cover: UI, event, Bloc, state, who emits, why the UI
    never changes state itself.

Your answer:
Bloc is an event-based state management pattern with a strict one-directional data flow. It separates business logic from the UI, and each part has one responsibility.

The UI shows the current state and captures user interaction. When the user does something, the UI adds an event to the Bloc, like LoginPressed. Events are plain 
classes describing what happened, and they are the Bloc's input. The Bloc sits between the UI and the repositories. It receives the event, runs the business logic, 
and emits a new state. Only the Bloc can emit. State is an immutable snapshot of what the UI should show, like loading, success or failure. The UI listens to the state 
stream through BlocBuilder or BlocListener and rebuilds.

The UI never changes state itself, because then there would be two sources of truth. Bugs become unpredictable, logic gets tangled into widgets, and I can't trace why 
something changed.

Compared with setState, which keeps state inside one widget and mixes logic with UI, Bloc keeps state and logic outside the widget tree. It can be shared across 
screens through the provider, rebuilds only the widgets that depend on it, and is easy to unit-test as plain Dart with a mocked repository. Every change is also 
traceable, since each one comes from an event, which BlocObserver can log
*/

/*
Q2. Why do Bloc states need value equality (Equatable or
    Freezed)?
    Cover: what the Bloc does when you emit a state equal to
    the current one, the one exception to that rule, and
    what happens to rebuilds if the state has no value
    equality.

Your answer:
By default Dart compares objects by identity, so two states with identical values are not equal. Bloc relies on == in its emit: if the new state equals the current 
state, the emit is ignored. It never reaches the stream, so BlocBuilder, BlocListener and BlocObserver don't see it, and no rebuild happens. That saves unnecessary 
work.

To make that work, states need value equality, with Equatable's props or Freezed's generated ==. Without it, every emitted state is a new object and counts as 
different, so the UI rebuilds on every emit even when nothing changed, and blocTest fails because expected and emitted states never compare equal.

Two things to remember: the initial state is never emitted, so it isn't delivered to listeners or included in test expectations, and a repeated equal emit, like the 
same error twice, is silently swallowed, so a snackbar listener won't fire again. I fix that by emitting loading in between

*/

/*
Q3. Cubit vs Bloc: when would you pick each?
    Cover: what they share, what a Bloc adds, what a Cubit
    cannot do.

Your answer:
Cubit and Bloc are both built on BlocBase: both hold a state, expose it as a stream, and are provided and consumed the same way in the UI. The difference is how 
changes are triggered.

A Cubit exposes methods. The UI calls increment(), and the Cubit runs the logic and emits a new state. It's simple, with little boilerplate. A Bloc adds an event 
layer: the UI calls add(Event), and an on<Event> handler processes it and emits. That gives a clear, traceable flow, since every state change is tied to an event, 
and it enables event transformers like debounce, droppable, restartable and sequential for concurrency control.

What a Cubit cannot do is use transformers, and it has no onEvent or onTransition in BlocObserver, so you see what changed but not why.

I pick a Cubit for straightforward operations like a counter, a theme toggle or simple form fields. I pick a Bloc when I need concurrency control, like 
search-as-you-type or a Pay button, or when explicit events and traceability matter, like auth flows. I can mix both, and moving a Cubit to a Bloc later is easy 
because the states and widgets stay the same

*/

/*
Q4. BlocBuilder, BlocListener and BlocConsumer, with
    buildWhen and listenWhen.
    Cover: what each is for and what its callback returns,
    when to use BlocConsumer, and the two filtering layers
    between emit and the screen.

Your answer:
BlocBuilder is for UI. Its builder returns a widget and may run many times, so it should have no side effects. BlocListener is for one-off actions like navigation or 
snackbars. Its listener returns void and runs once per state change, not for the initial state.
BlocConsumer combines the two, for when one bloc needs both. It's for readability, not performance.
There are two filtering layers. First, the bloc drops an emitted state that equals the current one, which is why we often use Equatable. Second, buildWhen and listenWhen 
compare previous and current states to decide whether to rebuild or run the listener.
*/

/*
Q5. context.read vs context.watch vs context.select.
    Cover: which subscribe, where each is allowed, what
    rebuilds, and why selecting a List is risky.

Your answer:

All three access a bloc through BuildContext, but they differ in subscription.
context.read returns the bloc without subscribing, so nothing rebuilds. I use it in onPressed, initState and other callbacks. It's technically allowed in build, but I avoid 
reading state that way because the UI can go stale.
context.watch subscribes, and rebuilds the widget owning that context on every new state.
context.select subscribes too, but rebuilds only when the selected value changes.
watch and select are not allowed outside the build phase, such as in onPressed, initState or dispose, because there's no rebuild to subscribe to there. select also can't be 
called with the parent's context inside lazy builders like ListView.builder's itemBuilder.
Finally, selecting a list is risky if I mutate it in place. The old and new values are the same object, so the change goes unnoticed. I always emit a new list

*/

/*
Q6. Providing a Bloc: where and how.
    Cover: BlocProvider create vs BlocProvider.value, who
    closes the Bloc, root-level vs screen-level scope,
    lazy creation, and RepositoryProvider with constructor
    injection.

Your answer:
BlocProvider(create: ...) creates and owns the Bloc, so it closes it automatically when the provider leaves the tree. BlocProvider.value only exposes an existing 
instance and never closes it, so I use it to pass a Bloc into a new subtree, like a pushed route, where the original create provider still owns it. I never create a 
Bloc inside .value, because every rebuild would make a new one and nothing would close it.

For scope, a root-level Bloc, like Auth or Theme, lives for the whole app. A screen-level Bloc is created and closed with its route or feature, which keeps state from 
leaking and frees resources.

Providers are lazy by default: the Bloc is created the first time something reads it. With lazy: false it's created immediately, which I use for Blocs that must start 
background work or side effects right away, like auth or connectivity. The catch with lazy is that a startup event added in create won't run until the first read.

For dependencies, I use RepositoryProvider above the Blocs to provide one shared repository, and each Bloc receives it by constructor injection: 
PostBloc(context.read<PostRepository>()). That gives one instance, easy mocking in tests, and Blocs that never build their own dependencies. It closes nothing, 
because repositories have no standard close. All providers must sit above whatever reads them.

*/

/*
Q7. Event transformers.
    Cover: the default, droppable, restartable and
    sequential, what restartable cancels and what it does
    not, and how you would get a debounce.

Your answer:
An event transformer decides how a Bloc handles an event that arrives while an earlier one is still running. I pass it as the transformer: parameter in on<Event>, 
and the built-in ones come from the bloc_concurrency package.

The default is concurrent(): handlers run at the same time, and there's no guarantee about the order they finish. sequential() queues events and runs them one at a 
time, in order, so I use it when order matters, like adjusting a balance, and the downside is extra waiting. droppable() ignores any event that arrives while a 
handler is running, and the dropped events are lost, so I use it for the login or pay button, where repeats are noise. restartable() keeps only the latest: a new 
event cancels the running handler, so its later emits are ignored and a newer result can't be overwritten by an older one. I use it for search-as-you-type.

What restartable does not do is cancel the HTTP request. The call still reaches the server, and only the response is ignored. To really cancel it, I'd use something 
like Dio's CancelToken.

Debounce is not built in. I write a custom transformer using stream_transform or rxdart's debounceTime, and combine it with restartable(), so it sends fewer requests 
and also ignores stale results

*/

/*
Q8. How do you test a Bloc?
    Cover: why it is easy, blocTest and its main parameters,
    how states are compared, what is and is not in expect,
    and how you mock the repository.

Your answer:
A Bloc is easy to test because it's plain Dart: no widgets and no BuildContext. Events go in, a stream of states comes out, so behaviour is predictable. And because 
the repository is injected through the constructor, I can pass a mock instead of a real network call. I use bloc_test with mocktail: class MockRepo extends Mock 
implements Repo {}, stubbed with when(...).thenAnswer(...).

blocTest builds the Bloc, optionally applies a seed, runs act to add events or call methods, waits for emits (with wait for debounce or timers), then compares the list 
of emitted states with expect. skip drops the first N emits, verify checks side effects like verify(() => repo.fetch()).called(1), and errors lists expected errors.

States are compared with ==, so they need Equatable or Freezed. Otherwise two identical-looking states are different objects and the test always fails. expect contains 
only states that were actually emitted: the initial state is not included, and an emit equal to the current state is ignored, so it doesn't appear either. 
expect: () => [] asserts that nothing was emitted.

*/

/*
========================================================
PART B — SCENARIOS
========================================================

Q9. DEBUG IT

  class CartState extends Equatable {
    final List<String> items;
    const CartState({this.items = const []});
    // copyWith and props [items] as usual
  }

  (a) void add(String item) {
        state.items.add(item);
        emit(state);
      }

  (b) final List<String> _items = [];
      void add(String item) {
        _items.add(item);
        emit(state.copyWith(items: _items));
      }

  Questions:
  - (a) What happens on the very first call, and why?
  - (b) What does the user see after the first add, and after
    the second add? Why?
  - Write the one-line fix for (b).

Your answer:
Both bugs mutate a list that the current state already holds, so the new state equals the old one and Bloc ignores the emit. In (a), I add to state.items and emit the 
same state object. With the default const [] it actually throws, because that list is unmodifiable, and with a mutable list the emit is ignored, so the UI never 
updates. In (b), copyWith makes a new state but reuses the same _items list. The first add works because the current state has a different list, but after that the 
current state holds _items itself, so the second add produces an equal state and is ignored. The user sees only the first item. The fix is to never mutate: 
emit(state.copyWith(items: [...state.items, item]))

*/

/*
Q10. THE REPEATING SNACKBAR

  On the login screen, after a failed login, EVERY keystroke
  in the email field shows the error snackbar again. The
  screen uses a BlocListener with no listenWhen, and the
  listener shows a snackbar when state.loginStatus is
  LoginState.error.

  Questions:
  - Why does it happen? (Why does typing trigger the
    listener, and why does the equal-state rule not help?)
  - Write the fix.
  - Why must the snackbar for a SECOND identical failure
    still appear when the user taps Login again? What line in
    the handler makes that work?

Your answer:

It happens because BlocListener without listenWhen runs on every state change. Typing in the email field emits a new state each time, because the email field changed, 
so the new state is not equal to the old one. That's why the equal-state rule doesn't help: it only drops identical states. The listener runs, sees loginStatus is 
still error, and shows the snackbar again
fix: listenWhen: (prev, curr) => prev.loginStatus != curr.loginStatus,
The status goes error, then loading, then error. Each step differs from the current state, so each is delivered, and listenWhen sees the status change from loading 
to error and fires. Without that line, the second error would equal the first, be swallowed by the equal-state rule, and the user would see nothing
*/

/*
Q11. DESIGN A SCREEN

  Design a products screen with: loading the list, a search
  box, pull-to-refresh, and an error state with a Retry
  button.

  Cover, in short bullets:
  - Events and states. (Union or single class? Why?)
  - Where the repository lives and how the Bloc gets it.
  - Which transformer for search and for refresh.
  - Which widgets (BlocBuilder, BlocListener,
    BlocConsumer or BlocSelector) for the list, the search
    box, a "no results" message and an error snackbar.
  - One test you would write.

Your answer:
I'd split the feature into five decisions.

1. Events and state. Events are ProductsFetched, ProductsRefreshed, SearchChanged(query) and RetryPressed. For state I'd use a single class with status, products, 
query and errorMessage, not a union. Search and refresh must keep the old list on screen while loading, or after a failed refresh, and a union's Loading and Failure 
variants carry no products, so the list would disappear. I'd use Equatable, or Freezed if the state grows.

2. Repository. One ProductRepository is provided by RepositoryProvider above the Bloc, and the Bloc receives it through its constructor: 
ProductsBloc(context.read<ProductRepository>()). That gives one shared instance, and in tests I can swap in a mock.

3. Transformers. Search uses a debounce of about 300 ms combined with restartable(), so it sends fewer requests and a stale response can never overwrite a newer one. 
Refresh uses droppable(), since repeated pulls while one is running are noise. Retry reuses the fetch handler, also droppable.

4. Widgets.

The list: BlocBuilder (or BlocSelector on products) with buildWhen so it rebuilds only when products or status change.
The search box: no builder. It just calls context.read<ProductsBloc>().add(SearchChanged(q)).
'No results' message: a small BlocSelector<..., bool> selecting products.isEmpty && query.isNotEmpty && status == success, so it rebuilds only when that flips.
Error snackbar: BlocListener with listenWhen on status, because it's a side effect. The Bloc emits loading before each attempt, so a repeated failure still triggers it.
Pull-to-refresh: RefreshIndicator whose onRefresh adds ProductsRefreshed. The error state with a Retry button is part of the builder and adds RetryPressed.
BlocConsumer only if one widget needs both build and listen.

5. One test. A blocTest that seeds a state with old products, adds ProductsRefreshed, and expects [loading (old products kept), success (new products)], with verify 
that fetchProducts was called once. The repository is a mocktail mock.

*/

/*
Q12. EQUATABLE OR FREEZED?

  Questions:
  - Give two advantages and two disadvantages of Freezed over
    Equatable plus a hand-written copyWith.
  - What is the null pitfall in a hand-written
    copyWith(file ?? this.file), and how does Freezed
    differ?
  - Which would you choose for a small project, and why?

Your answer:
Freezed generates ==, hashCode, toString and copyWith, so I write much less boilerplate and can't forget a field in props. It also supports sealed unions, which make 
impossible states unrepresentable. The disadvantages are the build_runner step with generated files, and extra dependencies and a learning curve.

There's also a null pitfall in a hand-written copyWith(file ?? this.file): passing null means 'not provided', so you can't clear a field. copyWith(file: null) keeps 
the old file. Freezed's generated copyWith tells 'not passed' from 'passed null', so clearing works. By hand I'd need a clearFile flag or a wrapper.

For a small project I'd choose Equatable: few fields, no code generation, easy to read. I'd switch to Freezed when the state grows, has nullable fields to clear, or 
needs union variants.

*/

void main() {}

/*
========================================================
                  END OF DAY 18
========================================================
*/
