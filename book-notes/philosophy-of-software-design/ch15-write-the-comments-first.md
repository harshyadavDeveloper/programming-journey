```text
==================================================
DAY: Friday | DATE: 18/12/2026 | CHAPTER 15: Write The Comments First
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Draft from the section titles and my memory.)
Most developers write comments last, and last-minute comments are poor
comments. Write them first, as part of the design: describe the abstraction
before you write the code. If a comment is hard to write or turns out long
and tangled, that is feedback that the design is wrong. This is a strategic
investment (Chapter 3): a small cost up front for better design and better
documentation.

SECTION NOTES
15.1 Delayed comments are bad comments: "later" often never happens, and by
     then the tricky details are forgotten. The code now feels obvious, so I
     can no longer see what a new reader will not understand.
15.2 Write the comments first. For a new class: (1) write the interface
     comment and the method signatures with empty bodies, (2) write
     comments for the main variables, (3) write comments inside method
     bodies as an outline, (4) then write the code.
     RED FLAG: Hard to Describe (if a simple comment for a method or
     variable is hard to write, the design is probably wrong).
15.3 Comments are a design tool: they capture the abstraction. A short,
     simple comment means a clean, deep abstraction. A long, complicated
     one means the abstraction is complicated or the module is shallow, so
     fix the design, not the wording.
15.4 Early comments are fun comments: design is the creative part, and
     writing the comment is writing down the design as it forms.
15.5 Are early comments expensive? Not very. Most of the effort is the
     design thinking I would do anyway. Typing the comment is a small
     fraction of total development time.
15.6 Conclusion: comments first improve the design and the documentation,
     because they are written while the design is fresh.

MEMORY HOOKS
- Comment first, code second.
- Cannot describe it simply? Redesign it.
- Long interface comment = complicated abstraction.
- Order: interface comment, variable comments, body outline, code.

EXAMPLE (required)
  /// Returns the trips the user can still edit, soonest first.
  /// Cancelled and past trips are excluded. Never returns null.
  Future<List<Trip>> getEditableTrips();     // written BEFORE the body
  // Hard to describe (red flag):
  // "Does different things with trips depending on the flag and also
  //  sometimes syncs." Redesign: two separate methods.

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. how to start
when I do not know the design yet.)

RECALL QUESTIONS (answer from memory first, then check below)
1. Why are comments written at the end usually bad?
2. What is the comment-first order for a new class?
3. How are comments a design tool?
4. Which red flag appears here?
5. Are early comments expensive? Why not?

ANSWERS (cover this until you have tried)
1. They get postponed, and the tricky details are forgotten. The code now
   seems obvious, so I cannot see what readers will miss.
2. Interface comment and signatures, then variable comments, then body
   outline comments, then the code.
3. A simple comment means a clean abstraction. A long, tangled one means
   the design needs work.
4. Hard to Describe.
5. No. The design thinking is needed anyway, so only a small typing cost
   is added.

REVIEW ON: 19/12/2026 (+1) | 21/12/2026 (+3) | 25/12/2026 (+7) | 08/01/2027 (+21)
==================================================
```
