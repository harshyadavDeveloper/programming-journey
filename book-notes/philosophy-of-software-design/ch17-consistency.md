```text
==================================================
DAY: Friday | DATE: 18/12/2026 | CHAPTER 17: Consistency
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Draft from the section titles and my memory.)
Consistency means similar things are done in similar ways, and different
things look different. It gives "cognitive leverage": once I learn how
something works in one place, I can reuse that knowledge everywhere. That
makes code more obvious and prevents mistakes. It must be actively
maintained, and it can be taken too far.

SECTION NOTES
17.1 Examples of consistency: names (the same name for the same purpose),
     coding style, interfaces (several classes implementing the same
     interface), design patterns (the same approach for the same kind of
     problem), and invariants (facts that are always true, such as "this
     list is always sorted" or "this is never null").
17.2 Ensuring consistency:
     - Document the conventions in one central place.
     - Enforce them automatically (linters, formatters, pre-commit hooks),
       because people do not read documents.
     - When in Rome, do as the Romans do: follow the conventions already in
       the code I am changing.
     - Do not change existing conventions just because I have a "better
       idea". A new convention is only worth it with a significant benefit
       and when all old code is updated too.
17.3 Taking it too far: do not force things that are really different to
     look the same, and do not apply a convention where it makes the code
     less clear. Consistency is for similar things.
17.4 Consistency reduces complexity and makes behavior more obvious. It
     takes discipline and is another case of the investment mindset.

MEMORY HOOKS
- Similar things look similar. Different things look different.
- Documents get ignored, tools do not: automate the check.
- Better idea is not a good enough reason to break a convention.

EXAMPLE (required)
  // Inconsistent: getTrips(), fetchUsers(), loadBookings() all do the same
  // kind of thing. Pick one verb for the same purpose.
  // Enforce: analysis_options.yaml + dart format + CI check on every PR.
  // Invariant: "repositories never return null; they return an empty list
  // or throw a typed exception."
  // Too far: naming a cache read and a network call both fetch() because
  // they "look alike", when they behave very differently.

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. when a team
should change a convention it already has.)

RECALL QUESTIONS (answer from memory first, then check below)
1. What is "cognitive leverage" in the context of consistency?
2. Name five places to apply consistency.
3. What are the four ways to ensure consistency?
4. When is it OK to change an existing convention?
5. How can consistency be taken too far?

ANSWERS (cover this until you have tried)
1. Learning something once and reusing it everywhere, so there is less to
   learn and fewer mistakes.
2. Names, coding style, interfaces, design patterns, invariants.
3. Document, enforce automatically, follow the existing conventions, and
   do not change conventions casually.
4. Only for a significant benefit, with all old code updated.
5. By forcing different things into the same pattern, or using a
   convention where it makes code less clear.

REVIEW ON: 19/12/2026 (+1) | 21/12/2026 (+3) | 25/12/2026 (+7) | 08/01/2027 (+21)
==================================================
```
