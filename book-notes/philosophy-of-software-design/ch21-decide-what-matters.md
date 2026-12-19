```text
==================================================
DAY: Saturday | DATE: 19/12/2026 | CHAPTER 21: Decide What Matters
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. 21.2 and 21.5 are from memory: check.)
A key design skill is telling what is important from what is not. Build the
system around the important parts, hide or shrink everything else, and make
the important things easy to see. Two mistakes: treating too many things as
important (clutter, more cognitive load) and missing what really is
important (hidden information, unknown unknowns).

SECTION NOTES
21.1 How to decide what matters:
     - Look for leverage: one solution that solves several problems.
     - Compare several options (Design it Twice, Chapter 11).
     - If still unsure (especially when less experienced), form a
       hypothesis, build on it, and learn from the result.
21.2 Minimize what matters: reduce the number of things a user has to know
     or care about. The tools are the earlier chapters: information
     hiding, pulling complexity downward, sensible defaults, general
     interfaces, and defining errors out of existence.
21.3 Emphasize what matters:
     - Prominence: put important things where they are easy to see.
     - Repetition: repeat key ideas so they stick.
     - Centrality: make the most important ideas the core structure of the
       design (for example, a device driver interface).
21.4 Mistakes:
     (1) Treating too many things as important: irrelevant method
         arguments, unnecessary shallow classes. This clutters the design
         and raises cognitive load.
     (2) Not recognizing what is important: crucial information is hidden,
         which causes unknown unknowns.
21.5 Thinking more broadly: this skill is not only for code. In writing,
     UI design and planning, separate the important from the unimportant
     and emphasize the former.

MEMORY HOOKS
- Decide what matters, minimize it, emphasize what is left.
- Leverage: one solution, many problems.
- Emphasize with: prominence, repetition, centrality.
- Two mistakes: too much marked important, or the important thing missed.

EXAMPLE (required)
  // Minimize: a widget with 3 required params and good defaults, not 15.
  // Prominence: put the key behavior in the first line of the doc comment.
  // Centrality: the TripRepository interface is the core the app is built
  // around, and everything else depends on it.
  // Mistake 1: a method takes BuildContext, userId and config but uses none.
  // Mistake 2: a method silently depends on global state, and nothing in its
  // signature or comment says so (unknown unknown).

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. how to know
whether I am treating too many things as important.)

RECALL QUESTIONS (answer from memory first, then check below)
1. What are the three ways to decide what matters?
2. How do you minimize what matters? Name two earlier chapters that help.
3. What are the three ways to emphasize what matters?
4. What are the two mistakes?
5. Why is this skill useful outside code?

ANSWERS (cover this until you have tried)
1. Look for leverage, compare options (Design it Twice), and use a
   hypothesis you build on and learn from.
2. Reduce what users must know: information hiding (5), pull complexity
   downward (8), defaults, defining errors out of existence (10).
3. Prominence, repetition, centrality.
4. Treating too many things as important, and missing what is important.
5. Any writing, UI or plan needs the important separated from the rest.

REVIEW ON: 20/12/2026 (+1) | 22/12/2026 (+3) | 26/12/2026 (+7) | 09/01/2027 (+21)
==================================================
```
