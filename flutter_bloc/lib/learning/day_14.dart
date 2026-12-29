/*
========================================================
   FLUTTER BLOC — DAY 14: EVENT TRANSFORMERS
========================================================

Lesson: bloc_concurrency (concurrent, sequential,
        droppable, restartable) and debounce

Topics:
- The default transformer
- What each of the four does
- Combining transformers with the equal-state rule
- Races in search-as-you-type
- Choosing a transformer

IMPORTANT:
- Everything in this file is predict-and-explain. Write
  code answers inside the answer comments.
- Assume the Login handler from Day 08:
    emit(loading); await request (takes 1000 ms);
    emit(success)
  The email and password are the same for both taps, so
  two success states are identical.
*/

/*
========================================================
Q1. UMBRELLA THEORY — EVENT TRANSFORMERS
========================================================

Explain this as if answering an interview question:
"What are event transformers in Bloc, and how do you
choose one?"

Cover these points:
- What problem do they solve, and where do you pass one?
- What is the default, and how does it behave?
- What does each of the four do?
- What does "cancel" mean for restartable, and what does it
  not do?
- Is debounce built in? How would you get it?
- Can a Cubit use them? Why or why not?

Your answer:
An event transformer decides how a Bloc handles an event that arrives while an earlier event is still being processed. I pass it as the transformer: parameter when I 
register the handler with on<Event>(). The built-in ones come from the bloc_concurrency package.

The default is concurrent(): every event's handler runs at the same time, with no ordering guarantee. sequential() queues events and runs them one at a time, in order, 
so I use it when accuracy matters, like adjusting a balance. droppable() ignores any event that arrives while a handler is running, and the dropped events are lost, so 
I use it for the pay or login button, where repeats are noise. restartable() keeps only the latest: when a new event arrives, the running handler is cancelled and the 
new one starts, which suits search-as-you-type.

One precision point on cancel: it cancels the handler's event subscription, so the old handler can't emit anything more. It does not cancel the underlying work. An 
HTTP request already in flight continues unless I use a cancellable client, like Dio's CancelToken.

Debounce is not built in. I write a custom transformer with stream_transform or rxdart, and combine it with restartable for search.

A Cubit can't use transformers, because it has no events, just methods calling emit. If I need that control, I use a Bloc, or guard the method manually.

*/


/*
========================================================
Q2. DOUBLE TAP ON LOGIN
========================================================

The user taps Login at t = 0 ms and again at t = 100 ms.
Each request takes 1000 ms and succeeds. Before the first
tap the state is initial.
*/
/*
Questions:
For each transformer (concurrent, droppable, sequential,
restartable), give:
- How many HTTP requests are sent?
- Which emits reach the UI, with their times? (Apply the
  equal-state rule.)
- Which emits are dropped or ignored, and which layer
  drops each?
- What does the user see over time?

Then answer:
- Which transformer would you use for Login, and why?
- What real problem does the default behaviour cause on a
  Pay button?

Your answer:
on<LoginPressed>(_onLogin, transformer: ...);

Future<void> _onLogin(event, emit) async {
  emit(state.copyWith(status: loading));
  await api.login();          // 1000 ms
  emit(state.copyWith(status: success));
}
With two taps 100 ms apart and 1000 ms requests: concurrent sends two requests. The UI sees loading at 0 and success at 1000, and the duplicate emits are ignored by 
the equal-state rule. Droppable sends one request, and the transformer drops the second event. Sequential sends two, one after the other, so the user sees loading, 
success, then loading and success again by 2000 ms. Restartable sends two requests too, because cancel stops the handler, not the HTTP call. The first handler's 
success is never emitted, so the UI shows success at 1100 ms.

For Login I use droppable: a second tap is noise, so it sends one request and avoids the double work. On a Pay button, leaving the default concurrent means two taps 
start two payment requests, so the user can be charged twice. I'd use droppable there, plus an idempotency key on the server for safety.

*/


/*
========================================================
Q3. THE SEARCH RACE
========================================================

A search-as-you-type Bloc handles SearchChanged by calling
the API and emitting the results. The user types "a", "ab"
and "abc" at t = 0, 100 and 200 ms. The API takes:
  "a"   -> 900 ms
  "ab"  -> 300 ms
  "abc" -> 600 ms
Each handler emits its results when its request returns.
*/
/*
Questions:
- With concurrent (the default): at what times do the
  three emits happen, and which results are showing at
  the end? Is that correct?
- With sequential: what is shown at the end, and when? What
  is the downside?
- With restartable: which emits happen, and which are
  ignored? What is shown at the end?
- Does restartable stop the HTTP requests for "a" and "ab"?
- What does a debounce of 300 ms add that restartable does
  not? Is debounce included in bloc_concurrency?

Your answer:
The requests return at 900 ms for 'a', 400 ms for 'ab', and 800 ms for 'abc'.

With concurrent, all three handlers run at once. The emits happen at 400, 800 and 900 ms, so the screen ends up showing the results for 'a', the oldest query, because 
it returned last. That's incorrect: an out-of-order response bug.

With sequential, each request waits for the previous one. The emits happen at 900, 1200 and 1800 ms. The final result is 'abc', which is correct, but the user waits 
1.8 seconds and passes through results they don't care about.

With restartable, each new event cancels the previous handler, so only the 'abc' handler emits, at 800 ms. The 'a' and 'ab' responses still arrive, but their emits 
are ignored. It's correct and the fastest. It does not stop the HTTP requests for 'a' and 'ab', because cancel stops the handler's subscription, not the network call. 
To cancel the call itself I'd need something like Dio's CancelToken.

Debounce adds something restartable doesn't: restartable only decides which result to use, but still sends a request per keystroke. A 300 ms debounce waits for a 
pause in typing, so it sends far fewer requests. It isn't in bloc_concurrency, so I write a custom transformer with stream_transform or rxdart and combine it with 
restartable

*/


/*
========================================================
Q4. CHOOSE AND WRITE
========================================================

Choose a transformer for each feature and justify it in
one sentence:

  (a) A Pay button.
  (b) Search-as-you-type.
  (c) "Add to cart" taps where each one changes the cart on
      the server and the order must be kept.
  (d) A refresh button on a live-score screen where only the
      latest refresh matters.
  (e) An increment button on a counter whose handler is
      synchronous and instant.

Then write (as code, in the answer comment) the import line
and the registration line for (a), and the registration
line for (b) (assume the handler is _onSearch).

Your answer:
(a) droppable. A second tap while a payment is running is noise, so it's ignored and the user can't be charged twice (plus an idempotency key on the server for safety).
(b) restartable. Each new keystroke cancels the previous handler so only the latest query's result is emitted (and I'd add a debounce to send fewer requests).
(c) sequential. Every tap changes server data and the order matters, so events are queued and processed one at a time, in order, with none lost.
(d) restartable. Only the latest refresh matters, so a new tap cancels the old handler and stale results are never emitted.
(e) concurrent (the default). The handler is synchronous and instant, so there's nothing to overlap or cancel, and no transformer is needed.

// (a) import and registration
import 'package:bloc_concurrency/bloc_concurrency.dart';

on<PayPressed>(_onPay, transformer: droppable());

// (b) registration
on<SearchChanged>(_onSearch, transformer: restartable());

*/

void main() {}

/*
========================================================
                  END OF DAY 14
========================================================
*/