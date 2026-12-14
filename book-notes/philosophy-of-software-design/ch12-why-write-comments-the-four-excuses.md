```text
==================================================
DAY: Monday | DATE: 14/12/2026 | CHAPTER 12: Why Write Comments? The Four Excuses
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Draft from the section titles and my memory.)
Good comments make a big difference to software quality. Developers skip
them with four excuses, and the chapter answers each one. The core idea:
code shows HOW something works, but an abstraction (what a module does, its
rules, why a decision was made) cannot be fully expressed in code. If
callers must read the implementation to use a module, the abstraction is
gone and the complexity is back.

SECTION NOTES
12.1 "Good code is self-documenting": mostly false. Good names help, but
     code cannot capture the informal parts of an interface (behavior,
     constraints, side effects, call order) or the reasons behind decisions.
12.2 "I don't have time": comments take a small slice of total effort and
     pay back many times over. This is the Chapter 3 idea again: invest a
     little now (strategic), save a lot later.
12.3 "Comments get out of date": it can happen, but is manageable. Keep
     each comment next to the code it describes, do not repeat the same
     information in several places, and check comments when reviewing diffs.
12.4 "All comments I have seen are worthless": many are (they repeat the
     code). That means writing good comments is a skill to learn, not that
     comments should be skipped. The next chapters teach it.
12.5 Benefits: comments capture what was in the designer's head but not in
     the code. They cut cognitive load and unknown unknowns (Chapter 2),
     make abstractions real, and help hide the implementation.
12.6 A different opinion (Clean Code): Martin treats comments as a failure
     to express yourself in code, a necessary evil, and prefers long
     descriptive names. Ousterhout disagrees: comments carry the
     abstraction and non-obvious reasoning that names cannot.

MEMORY HOOKS
- Code shows HOW. Comments show WHAT and WHY.
- No comments = no abstraction (callers must read the code).
- Four answers: can't capture abstraction / small cost / keep near code /
  learn to write good ones.

EXAMPLE (required)
  Future<void> sync() async {...}      // caller must read the body to know
  /// Uploads pending local changes, then downloads server changes made
  /// since the last sync. Safe to call repeatedly; overlapping calls are
  /// ignored. Throws [AuthExpiredException] if the token has expired.
  Future<void> sync() async {...}      // caller can use it without reading

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. where I draw
the line between a useful comment and noise.)

RECALL QUESTIONS (answer from memory first, then check below)
1. What are the four excuses for not writing comments?
2. Why can't good code be fully self-documenting?
3. How do you keep comments from going out of date?
4. What does Clean Code say about comments, and what is the counter-view?

ANSWERS (cover this until you have tried)
1. Code is self-documenting; no time; comments go stale; all comments I
   have seen are worthless.
2. Code cannot express an abstraction: behavior, constraints and reasons.
3. Keep them next to the code, avoid duplicating them, check them in diffs.
4. Martin: comments are a necessary evil. Ousterhout: comments carry
   abstraction and reasoning that code and names cannot.

REVIEW ON: 15/12/2026 (+1) | 17/12/2026 (+3) | 21/12/2026 (+7) | 04/01/2027 (+21)
==================================================
```
