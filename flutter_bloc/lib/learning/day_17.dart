/*
========================================================
   FLUTTER BLOC — DAY 17: FREEZED STATES AND SEALED UNIONS
========================================================

Lesson: Freezed state classes, sealed unions, exhaustive
        switch

Topics:
- Freezed instead of Equatable for a state class
- The equal-state rule with Freezed
- Sealed union states vs a status enum
- Exhaustive switch in the UI
- Choosing union vs single class

IMPORTANT:
- Write code answers inside the answer comments (as code,
  not as descriptions).
- Assume your Day 03 SwitchState: switchValue (bool, default
  false) and slider (double, default 0.4).
- Assume your Day 06 PostBlocState: postStatus (loading,
  success, failure), postList (default empty) and
  errorMessage (default '').
- Assume PostModel is a Freezed class with value equality.
*/

/*
========================================================
Q1. UMBRELLA THEORY — FREEZED AND SEALED IN BLOC
========================================================

Explain this as if answering an interview question:
"How would you use Freezed and sealed classes for Bloc
states?"

Cover these points:
- What does Freezed generate for a state class, and why
  can you drop Equatable?
- Why does the equal-state rule still work with Freezed?
- What does the sealed keyword give you, and what happens in
  a switch if you forget a variant?
- What problem does a union solve compared with a status
  enum plus nullable fields?
- When would you NOT use a union? Give one example.
- What do you need in pubspec for a state class, and is
  json_serializable needed?

Your answer:
Freezed generates ==, hashCode, toString and copyWith for a state class, so I can drop Equatable. The rest of the Bloc is unchanged, and the equal-state rule still 
works, because Bloc simply compares the new state to the current one with ==, and Freezed generates a value-based ==.
Marking the class sealed tells the compiler every subclass is known, so a switch over the state must handle all of them. If I add a variant and forget to handle it, 
it's a compile-time error, not a runtime bug.
A union solves the problem of a single class with a status enum and nullable fields, like status, data? and error?. That allows impossible combinations, such as 
success with null data, and forces null checks everywhere. With a union, Loading, Success(posts) and Failure(message) are mutually exclusive, and each carries only 
the fields that make sense, so posts is non-null in Success by construction.
I wouldn't use a union when the fields are independent and all present, like a form state with name, email and isSubmitting, where several things are true at once. 
I'd also avoid it when I want to keep old data on screen during a reload.
For setup, I need freezed_annotation in dependencies, and freezed and build_runner in dev dependencies, then run build_runner. json_serializable is only needed if 
I want JSON serialization.

*/

/*
========================================================
Q2. CONVERT A STATE TO FREEZED
========================================================

Task: write your Day 03 SwitchState as a Freezed class.
Include the part line.
*/
/*
Questions:
- Write the class.
- What do you delete compared with the Equatable version?
- Is super(const SwitchState()) still valid in the Cubit?
  Why?
- Does your buildWhen on slider need any change? Why or why
  not?

Your answer (write the code inside this comment):
import 'package:freezed_annotation/freezed_annotation.dart';

part 'switch_state.freezed.dart';

@freezed
class SwitchState with _$SwitchState {
  const factory SwitchState({
    @Default(false) bool switchValue,
    @Default(0.2) double slider,
  }) = _SwitchState;
}

class SwitchCubit extends Cubit<SwitchState> {
  SwitchCubit() : super(const SwitchState());

  void toggle(bool v) => emit(state.copyWith(switchValue: v));
  void setSlider(double v) => emit(state.copyWith(slider: v));
}

I write SwitchState as a Freezed class with the part line and a const factory with @Default values, then run build_runner. Compared with the Equatable version, 
I delete the Equatable import, the handwritten copyWith, the props getter, and the fields. super(const SwitchState()) is still valid, because the const factory keeps 
the defaults. And buildWhen on slider needs no change, since it compares a plain double field, and Freezed's generated == keeps the equal-state rule working.

*/

/*
========================================================
Q3. CONVERT POSTS TO A SEALED UNION
========================================================

Task: rewrite the Day 06 post state as a sealed union with
three variants: loading, success (carrying the posts), and
failure (carrying a message).
*/
/*
Questions:
- Write the union with Freezed.
- Write the two emit lines in the PostBloc handler (the
  success and the failure).
- Write the UI as a switch expression over the three
  variants.
- Name two impossible combinations that the old single-class
  state allowed.
- What compile-time error do you get if the switch is
  missing the failure case?
- Give one situation where this union is a worse fit than
  the old state, and why.

Your answer (write the code inside this comment):
import 'package:freezed_annotation/freezed_annotation.dart';

part 'post_state.freezed.dart';

@freezed
sealed class PostState with _$PostState {
  const factory PostState.loading() = PostLoading;
  const factory PostState.success(List<Post> posts) = PostSuccess;
  const factory PostState.failure(String message) = PostFailure;
}

Future<void> _onFetch(PostFetched event, Emitter<PostState> emit) async {
  try {
    final posts = await repo.fetchPost();
    emit(PostState.success(posts));
  } catch (e) {
    emit(PostState.failure(e.toString()));
  }
}

BlocBuilder<PostBloc, PostState>(
  builder: (context, state) => switch (state) {
    PostLoading() => const Center(child: CircularProgressIndicator()),
    PostSuccess(:final posts) => ListView.builder(
        itemCount: posts.length,
        itemBuilder: (_, i) => ListTile(title: Text(posts[i].title)),
      ),
    PostFailure(:final message) => Center(child: Text(message)),
  },
)

I write the state as a sealed Freezed union with three variants: loading, success(posts) and failure(message). In the handler, I emit PostState.success(posts) after 
the fetch and PostState.failure(e.toString()) in the catch. In the UI, I use a switch expression over PostLoading, PostSuccess and PostFailure. The old single-class 
state allowed impossible combinations like success with null posts, or failure with stale data. If I forget the failure case, the sealed class makes it a compile-time 
error because the switch isn't exhaustive. The union is a worse fit when I need to keep old data on screen while refreshing, because loading and failure don't carry 
the posts

*/

/*
========================================================
Q4. WHICH EMITS ARE DELIVERED?
========================================================

The PostBloc from Q3 starts at PostState.loading().

Scenario A: the first fetch handler does
  emit(PostState.loading());
  final posts = await repo.fetchPost();
  emit(PostState.success(posts));

Scenario B: the user taps Refresh. The Refresh handler does
  emit(PostState.loading());
  final posts = await repo.fetchPost();
  emit(PostState.success(posts));
and the posts are identical in content.

Scenario C: a different Refresh handler does only
  final posts = await repo.fetchPost();
  emit(PostState.success(posts));
and the posts are identical in content to the ones on screen.

Scenario D: the fetch fails with the same message twice in
a row, and the failure handler does only
  emit(PostState.failure('boom'));
(no loading emit in between).
*/
/*
Questions:
- A: which of the two emits are delivered to the UI? (Day 16
  correction.)
- B: which emits are delivered?
- C: is the success emit delivered? Why or why not?
- D: is the second failure delivered? Why or why not?

Your answer:

Bloc ignores any emit that equals the current state, and Freezed gives value equality. In A, the bloc already starts at loading, so the first loading emit is dropped 
and only success is delivered. In B, refresh goes from success to loading to success, and each differs from the current state, so both are delivered. In C, with no 
loading emit, success with identical posts equals the current state, so it's ignored. In D, a second failure with the same message equals the current one, so a 
listener won't fire again. I fix that by emitting loading between attempts.

*/

void main() {}

/*
========================================================
                  END OF DAY 17
========================================================
*/
