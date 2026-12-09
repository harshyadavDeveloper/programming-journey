# A Philosophy of Software Design: Reading Log

Author: John Ousterhout
One entry per chapter, newest at the bottom.

```text
==================================================
DAY: Monday | DATE: 07/12/2026 | CHAPTER 01: Introduction (It's All About Complexity)
==================================================

IN MY OWN WORDS (required)
The most fundamental problem in computer science is problem decomposition:
taking a big, complex problem and breaking it into pieces that can be solved
independently. Writing software is one of the purest creative activities
because there are almost no physical limits, only our imagination. The real
limit is how much complexity our brains can hold at once. That is why the
whole book is about fighting complexity.

There are two broad ways to fight complexity:
  1. Make code simpler and more obvious (for example, remove special cases
     and use names consistently).
  2. Encapsulate it, which is modular design: split the system into modules
     so a developer only deals with a small part of the complexity at a time.

Waterfall (design everything up front, then build, then test) does not work
for software of any real size, because we cannot see all the problems in
advance. Incremental (agile) development works better: design a small piece,
build it, learn from it, and fix design mistakes early before they spread.
Design never finishes. It continues as long as the software lives.

Reading other people's code helps me see good and bad approaches to problems
I am already solving. It also trains me to spot red flags (signs that a
design is more complicated than it needs to be), in their code and in mine.
Every increment gives me experience, so I make fewer mistakes on later
features.

KEY IDEAS (one line each)
- Core skill: decompose a complex problem into independent pieces.
- Software is limited by our ability to understand it, not by physics.
- Enemy = complexity. Weapons = simplicity + encapsulation (modular design).
- Waterfall fails for software. Design is continuous and incremental.
- Red flags = hints that a design is more complex than necessary.

EXAMPLE (required)
A restaurant: the customer orders from the menu and never needs to know how
the kitchen works. The menu is the simple interface and the kitchen is the
hidden complexity.

In Flutter, the same idea with a repository:

  // Without encapsulation: the screen knows HTTP and JSON details.
  final res = await dio.get('/trips');
  final trips = (res.data as List).map(Trip.fromJson).toList();

  // With encapsulation: the screen knows ONE simple method.
  final trips = await tripRepository.getTrips();

  // The repository hides HTTP, JSON parsing, caching, offline fallback.
  // If the API changes, only the repository changes, not every screen.

WHAT I FIXED AFTER REVIEW
- Waterfall did not "stop working anymore". It never worked well for large
  software, because problems cannot be predicted up front.
- Encapsulation and modular design are not exact synonyms. Modular design
  is the goal (relatively independent modules). Encapsulation / information
  hiding is the main tool that makes modules independent.
- Red flags are about spotting complexity in design, in my own code as well
  as in code I read, not only comparing "good vs bad approaches".
- Incremental development matters because it gives early feedback on the
  DESIGN, so mistakes are fixed before they spread through the codebase.
- Complexity is not defined yet. That happens in Chapter 2.

STILL CONFUSING (required)
(Harsh: write 1 real question here. Example to consider: "When can hiding
too much make a module harder to use or debug?")

REAL LIFE USES
- Clean Architecture layers (UI / domain / data) are modular design.
- A repository hides data-source details from the UI.
- Reviewing my own PRs and old code for red flags before merging.
- Reading open-source Flutter and Dart code to learn good and bad designs.
- Shipping small features and refactoring after each one (incremental).

RECALL QUESTIONS (answer from memory first, then check below)
1. What does the book call the most fundamental problem in computer science?
2. Why is software such a creative activity, and what is its real limit?
3. What are the two main ways to fight complexity?
4. Why does waterfall fail for software design?
5. What is a red flag, and how do I use them?
6. Are encapsulation and modular design the same thing? Explain.
7. Why do incremental changes lead to fewer design mistakes over time?

ANSWERS (cover this until you have tried)
1. Problem decomposition: splitting a complex problem into pieces that can
   be solved independently.
2. Few physical constraints, so imagination is the limit. The real limit is
   our ability to understand the system we are building.
3. Make code simpler and more obvious, and encapsulate it (modular design).
4. We cannot foresee all problems up front, so a design done once at the
   start will be wrong. Design must continue through the software's life.
5. A hint that code is more complex than needed. I use them to review both
   my own code and code I read.
6. No. Modular design is the goal; encapsulation (hiding details) is the
   main technique that achieves it.
7. Small increments give early feedback, so I fix design flaws before they
   spread, and I learn from each one.

REVIEW ON: 08/12/2026 (+1) | 10/12/2026 (+3) | 14/12/2026 (+7) | 28/12/2026 (+21)
==================================================
```
