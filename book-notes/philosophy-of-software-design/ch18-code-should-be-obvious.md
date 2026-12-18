```text
==================================================
DAY: Saturday | DATE: 19/12/2026 | CHAPTER 18: Code Should be Obvious
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Details in 18.2 are from memory: check.)
Code is obvious when a reader can understand it quickly and their first
guess about what it does is right. Obviousness is decided by the reader,
not the writer: if a reviewer says it is not obvious, then it is not, and
I fix it instead of arguing. Obvious code lowers cognitive load and cuts
unknown unknowns. RED FLAG: Nonobvious Code (meaning or behavior cannot be
understood from a quick read).

SECTION NOTES
18.1 Things that make code more obvious:
     - Good names (Chapter 14).
     - Consistency (Chapter 17).
     - White space: blank lines between logical blocks and tidy formatting.
     - Comments, when the code alone cannot be made obvious.
18.2 Things that make code less obvious:
     - Event-driven programming: no visible caller, handlers run
       implicitly, so control flow is hard to follow. Help the reader by
       saying in the handler's comment where and when it is called.
     - Generic containers (a Pair, a tuple): fields end up as getFirst /
       getSecond, which say nothing. Use a small class or named fields.
     - Different types for declaration and allocation: the reader sees one
       type but the behavior comes from another one.
     - Code that violates reader expectations: for example main returns
       but work continues, or a loop does something unexpected. Fix the
       code if possible, otherwise document the surprise.
18.3 The best test: the reader's view. Make the code obvious, and use code
     review feedback to find what is not.

MEMORY HOOKS
- Obvious = the reader's first guess is right.
- "Not obvious" from a reviewer is a fact, not a debate.
- Four obscurers: event-driven, generic containers, mismatched types,
  broken expectations.

EXAMPLE (required)
  // Less obvious: fields by position
  (int, String) user = loadUser();   print(user.$1);
  // More obvious: named fields or a small class
  ({int id, String name}) user = loadUser();   print(user.id);
  // Declared type hides behavior: .map() returns a lazy Iterable, so
  final names = trips.map(toName);   // re-runs on every names.length
  // Better: .toList() when I need a real list.
  // Broken expectation: a build() method that starts network calls.

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. how to judge
my own code as obvious or not.)

RECALL QUESTIONS (answer from memory first, then check below)
1. What does "obvious code" mean, and who decides?
2. Which red flag is in this chapter?
3. Name four things that make code more obvious.
4. Name four things that make code less obvious.
5. What do you do when a reviewer says the code is not obvious?

ANSWERS (cover this until you have tried)
1. A reader understands it quickly and guesses correctly. The reader
   decides, not the writer.
2. Nonobvious Code.
3. Good names, consistency, white space, comments.
4. Event-driven programming, generic containers, different declared and
   allocated types, code that violates reader expectations.
5. Treat it as true and change the code (or add a comment). Do not argue.

REVIEW ON: 20/12/2026 (+1) | 22/12/2026 (+3) | 26/12/2026 (+7) | 09/01/2027 (+21)
==================================================
```
