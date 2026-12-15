```text
==================================================
DAY: Tuesday | DATE: 15/12/2026 | CHAPTER 13: Comments Should Describe Things that Aren't Obvious from the Code
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Details from memory of the book: check.)
A comment is only worth writing if it tells the reader something the code
does not already show. Different kinds of comment add different things:
precision (units, limits), intuition (the big picture and the why), the
abstraction (interface comments), and decisions that span several modules.
The goal is that a reader can find what they need and change code with
confidence, without reverse-engineering it.

SECTION NOTES
13.1 Pick conventions: decide which comment kinds the project uses
     (interface, data member, implementation, cross-module) and a format,
     such as Dart /// doc comments, so they are consistent and easy to find.
13.2 Don't repeat the code. Test: could someone who has not seen the code
     write this comment just from the adjacent declaration? Then it adds
     nothing. Use different words than the names. RED FLAG: Comment Repeats
     Code.
13.3 Lower-level comments add precision: units, inclusive or exclusive
     bounds, whether null is allowed and what it means, who owns or frees
     it, invariants. Describe what a variable represents, not how it is
     changed.
13.4 Higher-level comments enhance intuition: explain what a block is
     trying to do and why, from a more abstract view, not line by line.
13.5 Interface documentation (the most important comments): describe the
     abstraction: what the class or method does, its arguments, result,
     side effects, exceptions and preconditions, so users never read the
     body. Keep implementation details out. RED FLAG: Implementation
     Documentation Contaminates Interface.
13.6 Implementation comments: say what the code is doing and why, not how.
     The code already shows how.
13.7 Cross-module design decisions: a decision that spans several modules
     has no natural home. Put the explanation in a central design-notes
     file with named sections, and point to it from the code that is
     affected.
13.8 Goal: make structure and behavior obvious, so readers find information
     quickly and change code with confidence.
13.9 Answers to the exercise in 13.5 (compare with my own answers).

MEMORY HOOKS
- Comments add what code cannot: units, why, big picture, abstraction.
- Use different words than the name.
- Four kinds: interface, data member, implementation, cross-module.
- Interface comment test: can I use it without reading the body?

EXAMPLE (required)
  // Repeats code (bad):   // Set retry count to 3
  final retryCount = 3;
  // Precision (good):
  /// Max retries after the first failure, so 4 attempts in total.
  final int maxRetries = 3;
  // Intuition (good): refresh the token first, otherwise the retry fails
  // with 401 again.
  // Cross-module: "Offline sync" in docs/design-notes.md

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. how long an
interface comment should be.)

RECALL QUESTIONS (answer from memory first, then check below)
1. What is the test for a comment that repeats the code?
2. What do lower-level comments add? Give three examples.
3. What do higher-level comments add?
4. What belongs in an interface comment, and what must stay out?
5. In implementation comments, what do you describe and what not?
6. Where do cross-module decisions go?
7. Name the four kinds of comment.

ANSWERS (cover this until you have tried)
1. Could someone write it from the adjacent declaration alone? If yes, it
   adds nothing.
2. Precision: units, inclusive or exclusive bounds, null meaning,
   ownership, invariants.
3. Intuition: what a block is for and why, from an abstract view.
4. In: behavior, arguments, result, side effects, exceptions,
   preconditions. Out: implementation details.
5. Describe what and why. Do not describe how.
6. A central design-notes file with named sections, referenced from the
   code involved.
7. Interface, data member, implementation, cross-module.

REVIEW ON: 16/12/2026 (+1) | 18/12/2026 (+3) | 22/12/2026 (+7) | 05/01/2027 (+21)
==================================================
```
