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

*/

void main() {}

/*
========================================================
                  END OF DAY 11
========================================================
*/