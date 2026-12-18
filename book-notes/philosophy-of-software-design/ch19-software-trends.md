```text
==================================================
DAY: Saturday | DATE: 19/12/2026 | CHAPTER 19: Software Trends
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Details in 19.3 and 19.5 are from memory: check.)
For every popular trend, ask one question: does it reduce complexity, or
add to it? Most trends contain a useful idea, but each can be misused. Use
the useful part and skip the rest. In short: interface inheritance is good,
implementation inheritance is risky, agile increments should be
abstractions (not features), unit tests are valuable, TDD can push me
toward tactical coding, patterns should not be forced, and getters and
setters are shallow.

SECTION NOTES
19.1 OOP and inheritance: classes that hide information are good.
     Interface inheritance (many implementations of one interface) is fine.
     Implementation inheritance ties a child to its parent (shared
     variables and methods), so the child cannot be understood alone and
     information leaks. Prefer composition.
19.2 Agile development: its core is incremental development with feedback,
     which is good (Chapter 1). Risk: it rewards quick features and
     tactical shortcuts. The increments should be abstractions, not
     features, and there must be time for design and cleanup.
19.3 Unit tests: valuable. They catch regressions and make refactoring
     safe, which makes continuous design improvement possible.
19.4 Test-driven development: writing tests first focuses on getting one
     feature working, not on finding the best design, which encourages
     tactical programming. One good use: for a bug fix, write the failing
     test first, then fix it.
19.5 Design patterns: a pattern is a ready solution for a common problem and
     gives a shared vocabulary. Use one when it fits. Do not bend the design
     to fit a pattern; overuse adds complexity (the decorator problem from
     Chapter 7).
19.6 Getters and setters: they expose instance variables through shallow
     methods that hide nothing. Prefer designs that do not expose state.
19.7 Challenge every new idea: does it reduce complexity and help produce
     simple abstractions? If not, avoid it.

MEMORY HOOKS
- Trend test: does it reduce complexity?
- Interface inheritance yes. Implementation inheritance careful.
- Increments = abstractions, not features.
- Test first for bug fixes.

EXAMPLE (required)
  // Interface inheritance (good): TripRepository with Api and Fake versions
  // Implementation inheritance (careful): BaseViewModel with 20 shared
  // methods every child depends on -> use composition (inject a helper)
  // Getter/setter (shallow): int get count => _count; set count(v) => _count = v;
  // TDD where it fits: bug found -> write failing test -> fix -> test passes
  // Pattern overuse: a Factory or Singleton for a class used once

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. where tests
should be written first and where after the design settles.)

RECALL QUESTIONS (answer from memory first, then check below)
1. What question should I ask about any software trend?
2. Interface vs implementation inheritance: which is risky and why?
3. What does the book say the increments in agile should be?
4. Why can TDD encourage tactical programming? Where does test-first fit?
5. When should a design pattern be used?
6. Why are getters and setters a weak design?

ANSWERS (cover this until you have tried)
1. Does it reduce complexity, or add to it?
2. Implementation inheritance: it couples child and parent and leaks
   information. Prefer composition.
3. Abstractions, not features.
4. It focuses on making one feature pass rather than on the best design.
   Test-first fits bug fixes.
5. When it genuinely fits the problem. Do not contort the design for it.
6. They are shallow: more interface, nothing hidden, internals exposed.

REVIEW ON: 20/12/2026 (+1) | 22/12/2026 (+3) | 26/12/2026 (+7) | 09/01/2027 (+21)
==================================================
```
