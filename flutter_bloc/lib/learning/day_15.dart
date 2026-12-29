/*
========================================================
   FLUTTER BLOC — DAY 15: REPOSITORYPROVIDER, LIFECYCLE,
                          BLOCOBSERVER
========================================================

Lesson: RepositoryProvider, create vs value, BlocObserver,
        Bloc-to-Bloc communication

Topics:
- Sharing repositories with RepositoryProvider
- BlocProvider(create) vs BlocProvider.value
- Closing and emitting after close
- BlocObserver callbacks and their order
- Communicating between Blocs

IMPORTANT:
- Everything in this file is predict-and-explain. Write
  code answers inside the answer comments.
*/

/*
========================================================
Q1. UMBRELLA THEORY — RepositoryProvider
========================================================

Explain this as if answering an interview question:
"What is RepositoryProvider and why use it?"

Cover these points:
- What does it provide, and how does a Bloc get its
  repository from it?
- How does it differ from writing PostBloc(PostRepository())
  inside each BlocProvider?
- Where must it sit relative to the Blocs that need it?
- What does MultiRepositoryProvider do?
- Does it close anything for you? Why or why not?
- Which earlier lesson is this the same idea as?

Your answer:
RepositoryProvider is a widget from flutter_bloc that provides a repository (or any plain service, like an API client) to the widget tree through an InheritedWidget 
underneath. It's the same idea as BlocProvider, but for objects that are not Blocs. A Bloc gets its repository by reading it from the context, like 
PostBloc(context.read<PostRepository>()), so the Bloc never creates the repository itself. It just receives it through its constructor, which is dependency injection.

Compared with writing PostBloc(PostRepository()) inside every BlocProvider, where each Bloc creates its own instance, RepositoryProvider gives one instance shared by 
every Bloc below it. With separate instances, Blocs can't share a cache or a logged-in session, and in tests I can't swap in a fake without editing widget code. 
It must sit above every Bloc that needs it, because context.read only looks up the tree, usually near the top above the BlocProviders. If it sits below, the lookup 
throws a ProviderNotFoundException. MultiRepositoryProvider is just tidy nesting for several repositories, the same way MultiBlocProvider is for blocs.

It does not close anything for you. A BlocProvider closes its Bloc because Blocs have a close() method and a defined lifecycle, but a repository is a plain Dart 
object with no standard dispose, so there is nothing to call. If a repository owns a stream or client, I close it myself. This is the same idea as the 
provider-placement lesson from the MultiBlocListener question and the dependency lookup lesson from BuildContext: providers go above whatever reads them, and the 
lookup goes up

*/

/*
========================================================
Q2. LIFECYCLE — THREE SCENARIOS
========================================================

(a) A screen provides ProfileBloc at screen level. A button
    on it pushes DetailsScreen with Navigator.push. Details
    calls context.read<ProfileBloc>().

(b) A teammate writes inside build:
      BlocProvider.value(value: CounterBloc(), child: Body())

(c) A Cubit method:
      Future<void> load() async {
        final data = await repo.fetch();
        emit(state.copyWith(data: data));
      }
    The user leaves the screen while the request is running.
*/
/*
Questions:
- (a) What goes wrong, and why? (Where does the pushed
  screen sit relative to the provider?) Show the one fix.
- (a) Who closes the Bloc in your fix, and why does that
  matter?
- (b) Name two problems.
- (c) What happens when the request returns, and what is the
  one-line guard? Is a Bloc handler affected the same way?

Your answer:
In (a), Navigator.push puts the new route under the Navigator, which is above the screen's provider, so Details can't find ProfileBloc and throws a 
ProviderNotFoundException. I fix it by wrapping the route's child in BlocProvider.value with the existing Bloc. The original BlocProvider that used create closes it, 
because .value never closes, which is right, since Details shouldn't close a Bloc the first screen still uses.

In (b), .value with a Bloc created inside build makes a new Bloc on every rebuild, losing state, and never closes it, so it leaks. I'd use create.

In (c), the Cubit is closed when the user leaves, so emit after the await throws a StateError. I guard with if (isClosed) return;. A Bloc handler is safe, because 
closing cancels its emitters and the late emit is ignored. The request still runs either way
*/

/*
========================================================
Q3. BLOCOBSERVER
========================================================

An AppBlocObserver overrides onCreate, onEvent,
onTransition, onChange, onError and onClose. It is set
before runApp.

Scenario 1: a CounterBloc is created, the user taps
Increment once, and the screen is closed.

Scenario 2: the same counter written as a CounterCubit with
an increment() method.
*/
/*
Questions:
- Scenario 1: list the observer callbacks in the order
  they fire.
- Scenario 2: which of those callbacks fire for the Cubit?
- Which callback tells you which event caused a change,
  and why can't a Cubit offer it?
- Where do you set the observer, and what does it
  observe?

Your answer:
A BlocObserver is a global listener for every Bloc and Cubit, set once with Bloc.observer before runApp. For a Bloc with one tap: onCreate first, then onEvent when 
Increment is added, then onTransition and onChange as the state goes from 0 to 1, and onClose when the screen closes. onError only fires if something throws.

For a Cubit, onCreate, onChange, onClose and onError fire, but not onEvent or onTransition, because a Cubit has no events. That is also why only a Bloc can tell you 
which event caused a change: onTransition carries the event, while a Cubit's onChange only shows the old and new state.

*/

/*
========================================================
Q4. BLOC-TO-BLOC COMMUNICATION
========================================================

When the user logs out (AuthBloc), the cart must be cleared
(CartBloc).

Option 1: inject AuthBloc into CartBloc's constructor and
          listen to its stream there.
Option 2: a BlocListener<AuthBloc, AuthState> in the UI that
          adds ClearCart to CartBloc.
Option 3: both Blocs use a shared repository that exposes a
          stream of the auth status.
*/
/*
Questions:
- Which option do the Bloc docs recommend against, and why?
- Give one advantage of Option 2 and one of Option 3.
- For Option 2: where must the BlocProviders for AuthBloc and
  CartBloc sit relative to the BlocListener, and what
  happens if they sit below it? (Day 08 Q4, Day 12 Q4)

Your answer:
The Bloc docs discourage Option 1, injecting one Bloc into another, because it couples them tightly, hides dependencies, makes testing harder, and you must manage the 
subscription yourself. Option 2, a BlocListener in the UI, keeps the Blocs independent and the wiring explicit. Option 3, a shared repository stream, works without any 
UI and lets both Blocs depend on an abstraction, so it's easy to test and usually my choice for domain logic like clearing a cart on logout.

For Option 2, both BlocProviders must sit above the BlocListener, because lookups only go up the tree. If they sit below, it throws a ProviderNotFoundException, and 
the fix is to move the listener into a child widget or use a Builder

*/

void main() {}

/*
========================================================
                  END OF DAY 15
========================================================
*/
