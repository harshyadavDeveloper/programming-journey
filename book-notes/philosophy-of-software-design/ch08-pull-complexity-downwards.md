```text
==================================================
DAY: Friday | DATE: 11/12/2026 | CHAPTER 08: Pull Complexity Downwards
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Details in 8.1 and 8.3 are from memory: check.)
When a module has unavoidable complexity, someone has to deal with it: the
developer of the module or every user of it. Most modules have many more
users than developers, so the developer should absorb the complexity and
keep the interface simple. Do not push it up to callers with extra
exceptions, extra parameters or "let the user decide".

SECTION NOTES
8.1 Editor text class: the text class itself handles the messy part (such
    as splitting and joining text into lines) so the UI and every other
    caller do not repeat that logic. One class suffers, many callers win.
8.2 Configuration parameters: exporting a parameter ("let the admin pick
    the retry interval") pushes the decision upward to someone who often
    knows less than the developer. Better: compute a good value
    automatically (for example from measured response times) and offer a
    parameter only as a last resort, with a good default.
    Ask: "Can the user pick a better value than I can compute?"
8.3 Taking it too far: do not pull down everything. Pull complexity down
    when (1) it is closely related to the class's existing functionality,
    (2) it simplifies many other places, and (3) it simplifies the class's
    interface. Pushing unrelated, application-specific logic into a low
    level class just makes that class messy.
8.4 When developing a module, take a little extra suffering on yourself to
    reduce the suffering of its users.

MEMORY HOOKS
- More users than developers, so the developer suffers.
- A parameter is a decision handed to someone with less information.
- Pull-down test: related? helps many callers? simpler interface? Need yes.

EXAMPLE (required)
  // Complexity pushed up: every caller handles 401s, retries and parsing
  final res = await dio.get('/trips');
  if (res.statusCode == 401) { await refreshToken(); /* retry... */ }
  // Pulled down: the API client does it once
  final trips = await api.getTrips();   // refresh, retry, errors inside
  // Parameters: retryDelay as a config option vs exponential backoff
  // computed inside the client.

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. where the
line is between pulling down and over-stuffing a class.)

RECALL QUESTIONS (answer from memory first, then check below)
1. Why should the module developer take on the complexity?
2. Why are configuration parameters often a bad sign? What to do instead?
3. What are the three conditions for pulling complexity downward?
4. Give an example of taking it too far.
5. State the chapter's lesson in one sentence.

ANSWERS (cover this until you have tried)
1. A module has many more users than developers, so absorbing it once is
   cheaper than every user dealing with it.
2. They push decisions to people who often know less. Compute a sensible
   value automatically and keep a parameter as a last resort with a good
   default.
3. Closely related to the class's functionality, simplifies many other
   places, and simplifies the class's interface.
4. Moving application-specific logic (such as UI behavior) into a low-level
   class that it does not belong in.
5. Take a little extra suffering on yourself to reduce your users' suffering.

REVIEW ON: 12/12/2026 (+1) | 14/12/2026 (+3) | 18/12/2026 (+7) | 01/01/2027 (+21)
==================================================
```
