/*
========================================================
   FLUTTER — DAY 06: ASYNC IN FLUTTER
   (FutureBuilder VS StreamBuilder, ISOLATES, CONTEXT AFTER
    AN AWAIT)
========================================================

Rules:
- Answer from memory, without looking at the lesson.
- Each answer is 2 to 4 sentences, in your own words.
- If you blank, write "blank". That tells me what to re-teach.
- Lead with the answer in your first sentence.
- After checking, mark each answer: solid / shaky / missed.
- About 40 minutes in total.

Most asked in interviews: Q1, Q2, Q3, Q5.

========================================================
STEP 0. QUICK RECALL FROM DAYS 2 TO 4 (one line each)
========================================================

a) (Day 2) What does Flutter check to reuse an element?
b) (Day 2) Why does State survive a rebuild?
c) (Day 3) What is the order of the lifecycle methods when a
   State is first created?
d) (Day 4) Name the rendering pipeline phases in order.
e) (Day 4) Why does const skip work during a rebuild?

Your answers:


========================================================
Q1. FutureBuilder (MOST ASKED)
========================================================

"What is FutureBuilder, and what do you check inside its
builder?"

Your answer:
FutureBuilder is a StatefulWidget that helps us build our UI based on the state of an asynchronous Future.
Internally, it maintains an AsyncSnapshot, which provides information about the current state of the Future.
Inside its builder, I generally check the connectionState to see whether the Future is still waiting, hasError to handle errors, and hasData to access the successfully 
returned data.
Based on these conditions, I display a loading indicator, an error message, or the actual UI.
One important thing is that I should not create the Future inside the build method because every rebuild can trigger the asynchronous operation again. I prefer initializing 
it in initState and passing it to FutureBuilder.


========================================================
Q2. DON'T CREATE THE FUTURE IN build (MOST ASKED)
========================================================

"Why should you not create the Future inside build when using
FutureBuilder? Explain what happens and give the fix."

Your answer:
We should avoid creating a Future directly inside the build method because build can execute multiple times, and each rebuild may create a new Future.
When FutureBuilder receives a new Future, it starts listening to that Future, which can cause the asynchronous operation, such as an API call, to execute again.
To avoid unnecessary repeated calls, I create and store the Future in initState and pass that stored Future to FutureBuilder. This way, normal widget rebuilds won't restart 
the same asynchronous operation.

========================================================
Q3. FutureBuilder VS StreamBuilder (MOST ASKED)
========================================================

"What is the difference between FutureBuilder and StreamBuilder,
and when do you use each?"

Your answer:
The main difference between FutureBuilder and StreamBuilder is how they handle asynchronous data.
FutureBuilder is used when an asynchronous operation returns a single result, such as fetching user details from an API.
StreamBuilder is used when we expect multiple values over time, such as live chat messages, sensor updates, or real-time data.
Both widgets rebuild their UI based on the latest AsyncSnapshot.
One important difference is that streams can be either single-subscription or broadcast streams. A single-subscription stream allows only one listener, whereas a broadcast 
stream supports multiple listeners.
So, I use FutureBuilder for one-time asynchronous results and StreamBuilder for continuous data updates.


========================================================
Q4. WHICH APPROACH WHEN?
========================================================

"You need to show data that loads from an API. When would you use
FutureBuilder, when initState plus setState, and when a state
management solution?"

Your answer:
I choose the approach based on the complexity and scope of the requirement.
For a simple API call where the result is only needed within one widget, I would use FutureBuilder because it handles loading, success, and error states conveniently.
If I need more control over the operation, such as implementing retries, pull-to-refresh, or combining multiple API calls, I might use initState with setState.
For larger applications, where data needs to be shared across multiple screens, cached, or managed independently of the UI, I would prefer a state management solution.
Personally, I generally prefer state management for complex application flows, but I wouldn't introduce that extra complexity for a simple use case.


========================================================
Q5. await IS NOT ENOUGH (MOST ASKED)
========================================================

"Why doesn't await help when you have heavy computation, like
parsing a huge JSON file? What do you do instead, and what are the
limits?"

Your answer:

Await doesn't solve CPU-heavy computation because it only waits for an asynchronous operation; it doesn't move synchronous CPU work to another thread.
For example, if I parse a huge JSON file on the main UI isolate, that computation can block the event loop and cause UI jank.
To avoid this, I can use isolates. For one-time CPU-intensive tasks, I can use compute() or Isolate.run(). For long-running background workers, I can use Isolate.spawn().
There are some trade-offs: isolates have startup and communication overhead, they don't share mutable memory, and they cannot directly access the UI.
So I would use isolates for genuinely CPU-intensive work, not for every small operation.


========================================================
Q6. STREAMBUILDER STATES
========================================================

"What connection states does a StreamBuilder go through for a
stream that emits a few values and then closes?"

Your answer:
A StreamBuilder can go through four connection states.
Initially, it can be in none when there is no stream. Once a stream is provided, it moves to waiting until the first event arrives.
When the stream starts emitting events, it moves to active. It remains active while receiving further events.
Finally, when the stream closes, it moves to done.

So the typical lifecycle is none, waiting, active, and done.


========================================================
Q7. CONTEXT AFTER AN AWAIT
========================================================

onPressed: () async {
  await api.save();
  Navigator.of(context).pop();
}

"What can go wrong here, and what is the fix?"

Your answer:

The issue here is that the widget might get disposed while the API call is still running.
Because await pauses the function until the API call completes, the user could navigate away during that time. When the API call finishes, the code resumes and tries to use 
the BuildContext of a widget that is no longer mounted.
To prevent this, I check context.mounted after the await before performing navigation.
If I'm inside a State class, I can use the mounted property instead.


========================================================
RECALL PLAN (out loud, cover the page)
========================================================

Tomorrow, in 3 days, in a week:
1. What does FutureBuilder do inside, and why not create the
   Future in build?
2. Future vs Stream: which builder for which?
3. Why await doesn't fix heavy computation, and what does.
4. The fix for context after an await.
5. (Day 5) Why does a ListView in a Column fail, and the fixes?
*/
