/*
========================================================
   FLUTTER BLOC — DAY 16: TESTING A BLOC
========================================================

Lesson: blocTest, mocktail, seed, expect, verify

Topics:
- How blocTest works
- States compared with ==
- Initial state and dropped emits
- Mocking a repository
- Which parameter catches which bug

IMPORTANT:
- Nothing needs to be run. Write code answers inside the
  answer comments. (To try them, put them in a test/ file
  and run flutter test.)
- Assume your Day 02 CounterBloc and CounterState:
  CounterState has counter (default 0), copyWith and
  props [counter]. ResetCounterEvent emits
  state.copyWith(counter: 0).
- Assume your Day 06 PostBloc:
    on<PostFetched>: try {
      val = await repo.fetchPost();
      emit(state.copyWith(postStatus: success,
          errorMessage: 'success', postList: val));
    } catch (err) {
      emit(state.copyWith(postStatus: failure,
          errorMessage: err.toString()));
    }
  PostBlocState defaults: postStatus loading,
  postList const [], errorMessage ''. It extends Equatable.
  A list called posts of PostModel objects is available.
*/

/*
========================================================
Q1. UMBRELLA THEORY — HOW DO YOU TEST A BLOC?
========================================================

Explain this as if answering an interview question:
"How do you unit-test a Bloc?"

Cover these points:
- Why is a Bloc easy to test? Which earlier lesson makes it
  possible to mock its repository?
- What does blocTest do, step by step?
- Is the initial state part of expect? What does
  expect: () => [] mean?
- How are the expected and emitted states compared, and why
  does that make Equatable (or Freezed) important?
- What do seed and verify do?
- Which package do you use to mock the repository?

Your answer:
A Bloc is easy to test because it's plain Dart: no widgets, no BuildContext. The input is events, the output is a stream of states, so behaviour is predictable. And because the repository is injected through the constructor, I can pass a mock instead of a real network call. 
I use mocktail for that: class MockRepo extends Mock implements Repo {}, and I stub it with when(...).thenAnswer(...).

I use blocTest from the bloc_test package. It builds the Bloc, optionally applies a seed state, runs act to add events, waits for the Bloc to finish (with wait if 
there's a debounce), then compares the list of emitted states with expect.

The initial state is not part of expect, only states actually emitted. So expect: () => [] means the Bloc emitted nothing. seed sets the starting state, so I can test 
a transition from, say, a loaded state without replaying earlier events. verify checks side effects, like that the repository was called exactly once with the right 
arguments.

Expected and emitted states are compared with ==. Without Equatable or Freezed, two states with identical values are different objects and compare unequal, so the test 
always fails. That's why every state class should have value equality

*/


/*
========================================================
Q2. WRITE THE TESTS
========================================================

Skeleton:

  group('PostBloc', () {
    late MockPostRepository repo;
    setUp(() { repo = MockPostRepository(); });
    // your tests here
  });
*/
/*
Tasks:
- Write a blocTest for the success case (the repository
  returns posts).
- Write a blocTest for the failure case (the repository
  throws Exception('boom')).
Questions:
- What exact errorMessage do you expect in the failure test?
- Why is the initial loading state not in either expect list?
- What would go wrong if PostBlocState did not extend
  Equatable?

Your answer (write the code inside this comment):
I mock the repository with mocktail and stub it in setUp: thenAnswer returning posts for success, and a thrown Exception('boom') for failure. Each blocTest builds the 
Bloc with the mock, adds the fetch event in act, and checks expect. On success I expect the success state with the posts, and I verify the repository was called once. 
On failure I expect the failure state with the error message, which is 'Exception: boom' if the Bloc uses toString().

The initial loading state isn't in expect because blocTest records only emitted states, and the initial state is never emitted. If the handler emits loading again, it 
equals the current state, so the equal-state rule ignores it. And without Equatable, identical-looking states are different objects, so the comparison would always 
fail
*/


/*
========================================================
Q3. PASS OR FAIL
========================================================

Using the CounterBloc, say pass or fail for each test and
explain why. For each failure, give the fix.

(a)
  blocTest<CounterBloc, CounterState>(
    'increment',
    build: () => CounterBloc(),
    act: (bloc) => bloc.add(IncrementCounterEvent()),
    expect: () => [const CounterState(counter: 1)],
  );

(b) The same test as (a), but CounterState does NOT extend
    Equatable.

(c)
  blocTest<CounterBloc, CounterState>(
    'reset',
    build: () => CounterBloc(),
    act: (bloc) => bloc.add(ResetCounterEvent()),
    expect: () => [const CounterState(counter: 0)],
  );

(d)
  blocTest<CounterBloc, CounterState>(
    'reset from three',
    build: () => CounterBloc(),
    seed: () => const CounterState(counter: 3),
    act: (bloc) => bloc.add(ResetCounterEvent()),
    expect: () => [const CounterState(counter: 0)],
  );

(e)
  blocTest<CounterBloc, CounterState>(
    'increment then decrement',
    build: () => CounterBloc(),
    act: (bloc) {
      bloc.add(IncrementCounterEvent());
      bloc.add(DecrementCounterEvent());
    },
    expect: () => [
      const CounterState(counter: 1),
      const CounterState(counter: 0),
    ],
  );
*/
/*
Your answer:
(a) passes: the counter goes from 0 to 1, a real change. (b) fails, because without Equatable two identical states compare by identity, so I extend Equatable and put 
the fields in props. (c) fails: the Bloc starts at 0, reset emits 0, the same state, so the equal-state rule drops it and nothing is emitted. I'd either expect an 
empty list or seed a non-zero counter. (d) passes: seeded at 3, reset emits 0, a real change, and the seed isn't counted. (e) passes: it goes 0 to 1 to 0, and each 
emit differs from the one before
*/


/*
========================================================
Q4. WHICH PARAMETER?
========================================================

For each situation, name the blocTest parameter (or mocktail
call) you would use and explain in one sentence:

  (a) The handler forgot emit(loading). Which part of the
      test catches it?
  (b) The Bloc must call repo.fetchPost() exactly once.
  (c) The test must start with three items already selected
      in a list.
  (d) A debounced search must be given 300 ms before its
      result is checked.
  (e) The repository must throw an exception in the test.
  (f) An event that changes nothing should emit nothing.
      How do you assert that?

Your answer:
(a) expect. It compares the full list of emitted states, so a missing loading makes the list differ and the test fails.
(b) mocktail verify. In blocTest's verify: I write verify(() => repo.fetchPost()).called(1) to assert the exact call count.
(c) seed. It sets the starting state, so I can begin with three items selected without replaying events.
(d) wait. wait: const Duration(milliseconds: 300) makes the test wait for the debounce before comparing.
(e) mocktail when(...).thenAnswer(... throw ...). It stubs the repository to throw, usually in setUp.
(f) expect: () => []. An empty list asserts that nothing was emitted.
*/

void main() {}

/*
========================================================
                  END OF DAY 16
========================================================
*/