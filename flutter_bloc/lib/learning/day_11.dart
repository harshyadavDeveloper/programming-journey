/*
========================================================
   FLUTTER BLOC — DAY 11: CUBIT vs BLOC
========================================================

Lesson: Cubit, plus converting your switch app to a Cubit

Topics:
- What a Cubit is and what it shares with a Bloc
- What disappears when you move from Bloc to Cubit
- The equal-state rule inside a Cubit
- Choosing between Cubit and Bloc

IMPORTANT:
- Everything in this file is predict-and-explain. All
  code sits inside comments. Write Q2's answer as code
  inside the answer comment.
- Assume:

  class SwitchCubit extends Cubit<SwitchState> {
    SwitchCubit() : super(const SwitchState());

    void toggleNotification() =>
        emit(state.copyWith(switchValue: !state.switchValue));
    void updateSlider(double value) =>
        emit(state.copyWith(slider: value));
  }

  SwitchState has switchValue (default false) and slider
  (default 0.4), with props [switchValue, slider].
*/

/*
========================================================
Q1. UMBRELLA THEORY — CUBIT vs BLOC
========================================================

Explain this as if answering an interview question:
"What is the difference between Cubit and Bloc, and when
would you choose each?"

Cover these points:
- What does a Cubit have in common with a Bloc?
- How does the data flow differ, step by step?
- What did you delete when converting your switch app
  from Bloc to Cubit?
- What does a Bloc offer that a Cubit does not? (Give two
  things.)
- Why do BlocProvider, BlocBuilder and BlocListener work
  with both?
- Can one project use both?

Your answer:
Cubit and Bloc are both state management solutions from the Flutter Bloc package. Both extend the same base class, BlocBase, 
and provide state management through streams.
The main difference is how they handle user actions. In Cubit, we define methods directly inside the Cubit class. The UI calls these 
methods, the Cubit executes the business logic and emits a new state. In Bloc, we have an additional event layer. The UI dispatches an 
event using add(), the Bloc receives that event, processes it through the corresponding event handler and emits a new state.

When converting my switch application from Bloc to Cubit, I removed the events file, event classes and event handlers. I replaced them with direct methods inside 
the Cubit and called those methods from the UI.
One advantage Bloc offers over Cubit is an event-driven architecture, which provides a clear separation between user actions and resulting UI states.
Another advantage is event transformation and concurrency control. Using event transformers, we can control whether events should execute concurrently, 
sequentially, be dropped or restart previous operations.
BlocProvider, BlocBuilder and BlocListener work with both because they depend on common state-stream interfaces rather than how the state management 
solution processes actions.
And yes, we can use both in the same project. I would generally prefer Cubit for straightforward operations and Bloc when a feature benefits from explicit 
events, more structured event handling or concurrency control.

*/

/*
========================================================
Q2. CONVERT A BLOC TO A CUBIT
========================================================

Given this Bloc:

  abstract class QuoteEvent extends Equatable { ... }
  class QuoteRequested extends QuoteEvent {}
  class QuoteRated extends QuoteEvent {
    final int stars;
    const QuoteRated(this.stars);
  }

  class QuoteBloc extends Bloc<QuoteEvent, QuoteState> {  
    final QuoteRepository _repo;

    QuoteBloc(this._repo) : super(const QuoteState()) {
      on<QuoteRequested>(_load);
      on<QuoteRated>(_rate);
    }

    Future<void> _load(
      QuoteRequested event,
      Emitter<QuoteState> emit,
    ) async {
      emit(state.copyWith(status: QuoteStatus.loading));
      try {
        final quote = await _repo.fetchQuote();
        emit(state.copyWith(status: QuoteStatus.success, quote: quote));
      } catch (e) {
        emit(state.copyWith(status: QuoteStatus.failure));
      }
    }

    void _rate(QuoteRated event, Emitter<QuoteState> emit) {
      emit(state.copyWith(stars: event.stars));
    }
  }

Assume QuoteState and QuoteStatus already exist and stay
unchanged.
*/
/*
Tasks:
- Write QuoteCubit, with the same repository passed
  through the constructor and one method per event.
- Write the two lines in the UI that replace the two
  .add(...) calls.
- Which events or classes can you delete?

Your answer (write the code inside this comment):

class QuoteCubit extends Cubit<QuoteState>{
  final QuoteRepository _repo;
  QuoteCubit(this._repo) : super(const QuoteState());

  Future<void> load() async{
    emit(state.copyWith(status: QuoteStatus.loading));
      try {
        final quote = await _repo.fetchQuote();
        emit(state.copyWith(status: QuoteStatus.success, quote: quote));
      } catch (e) {
        emit(state.copyWith(status: QuoteStatus.failure));
      }
  }

  void rate(int starts){
  emit(state.copyWith(stars: stars));
  }
}

// in the ui :
context.read<QuoteCubit>().load();
context.read<QuoteCubit>().rate(4);

we can delete QuoteEvent, QuoteRequested, QuoteRated assuming not other class use it.

*/

/*
========================================================
Q3. THE EQUAL-STATE RULE INSIDE A CUBIT
========================================================

Using the SwitchCubit above:

  1. The app opens. The slider BlocBuilder (with
     buildWhen: previous.slider != current.slider) builds
     once.
  2. The user drags the slider to 0.7, then to 0.2.
  3. The user presses a button that calls
     updateSlider(0.2) again.
  4. The user toggles the switch.
*/
/*
Questions:
- How many times does the slider builder run in total?
- Does the third step's emit reach the UI? Explain by
  comparing the new state with the current state.
- Is this the same behaviour as in your Bloc version? Why
  is it the same?
- Remove buildWhen from the slider builder. Does the
  count change after step 4? Which of the two filtering
  layers from Day 08 Q1 is responsible for each step?

Your answer:
slider builder runs for a total of 3 time. initial build, user slider to 0.7 and then slide to 0.2.
Flutter Bloc has two levels of filtering. 
The first happens inside BlocBase when emitting states. If the new state is equal to the current state, the emission is suppressed.
The second happens at the UI level through buildWhen. Even if a new state is emitted, buildWhen can prevent a particular BlocBuilder from rebuilding.
Cubit and Bloc share the same underlying state emission mechanism, so this behaviour applies to both

note: Removing buildWhen doesn't disable equality checking. It only removes the UI-level filtering.

*/

/*
========================================================
Q4. CHOOSE: CUBIT OR BLOC
========================================================

Decide whether each feature should be a Cubit or a Bloc,
and justify each in one sentence:

  (a) A dark-mode toggle.
  (b) A search box that should wait until the user stops
      typing for 300 ms before calling the API.
  (c) A login button that must ignore a second tap while
      the first request is running.
  (d) A simple counter.
  (e) A feature where you must see exactly which event
      caused each state change, such as a payment flow.

Your answer:
a: cubit: A simple state transition between light and dark themes doesn't need a separate event-processing layer.
b: bloc: Bloc supports event transformers, such as debounce, which can delay processing until the user stops generating search events for the specified duration.
c: bloc: You can use the droppable() event transformer. while login event is beign processed, subsequent login events are ignored.
d: cubit: A counter only needs methods such as increment() and decrement(). Introducing event classes would add unnecessary complexity.
e: bloc: Bloc is a good choice because every action can be represented as an explicit event. for e.g: PaymentInitiated, PaymentVerificationRequested and etc.

I don't choose based on how simple or complex a feature is, because a Cubit can handle complex logic just fine. I choose based on whether the events carry value. 
If I need control over how events are processed, like debouncing a search, dropping duplicate taps on a payment button, or cancelling stale requests with restartable, 
or if I want a clear audit trail of what triggered each state change, I use Bloc. If it's just 'call a method, emit a new state,' I use Cubit because it's less 
boilerplate for the same result. I also start with a Cubit by default and migrate to Bloc when I hit one of those needs, which is easy since the state classes stay 
the same

*/

void main() {}

/*
========================================================
                  END OF DAY 11
========================================================
*/
