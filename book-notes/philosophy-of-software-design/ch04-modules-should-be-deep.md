```text
==================================================
DAY: Tuesday | DATE: 08/12/2026 | CHAPTER 04: Modules Should Be Deep
==================================================

IN MY OWN WORDS (required)
One of the best ways to manage complexity is to design the system so that
a developer only deals with a small fraction of the overall complexity at
any given time. This is modular design: break a complex system into a
collection of modules that are relatively independent.

Modules can never be fully independent. They call each other's functions,
share values and so on, and each of those links is a dependency. To keep
dependencies small, every module is split into an interface (what it does)
and an implementation (how it does it). Other code only needs the
interface. The best modules are DEEP: a simple interface hiding a lot of
functionality.

SECTION-BY-SECTION NOTES

4.1 Modular design
- A module is any unit with an interface and an implementation: a class,
  a method, a subsystem or a service.
- Goal: minimize dependencies between modules, so a change in one module
  rarely forces a change in another.
- Interface = what a developer must know to use the module.
  Implementation = the code that does the work, hidden from users.
- The interface is a cost paid by everyone who uses the module. The
  implementation is only the maintainer's concern. So keep interfaces
  small and push complexity into the implementation.

4.2 What's in an interface?
- Formal part: written in code and checked by the language. Method
  signatures, parameter types, return types, exceptions.
- Informal part: everything else a user must know. High-level behavior,
  side effects, constraints, ordering rules ("call open() before read()"),
  assumptions. Only comments can describe it and the compiler cannot
  enforce it.
- The informal part is usually the bigger and more dangerous part. It
  creates obscurity and unknown unknowns (Chapter 2).
- Rule: anything a user must know to use the module correctly IS part of
  its interface, whether or not I documented it.

4.3 Abstractions
- An abstraction is a simplified view of something that leaves out the
  unimportant details. A module's interface is the abstraction it offers.
- Two ways to get it wrong:
  1. Include details that are NOT important: the interface grows and
     cognitive load goes up.
  2. Leave out details that ARE important: a "false abstraction", which
     causes obscurity and bugs.
  Example: a file system hides disk blocks (fine). But a database that
  needs to know when data is really on disk cannot treat write() as done
  and ignore flushing. That detail is important.
- A detail is important if users would make mistakes without it.
- Good abstraction = only the details that matter are visible.

4.4 Deep modules
- Rectangle model: area = functionality (the benefit), top edge = interface
  (the cost). Best modules have a large area with a short top edge.

      DEEP                         SHALLOW
      +----+                       +------------------+
      |    |                       |                  |
      |    |                       +------------------+
      |    |
      |    |
      +----+
      top edge = interface (cost)  area = functionality (benefit)

- Example: Unix file I/O has about five basic calls (open, read, write,
  lseek, close). Behind them are directories, permissions, disk layout,
  caching, concurrency and different devices.
- Example: a garbage collector has no interface at all. It is entirely
  internal, which makes it the deepest possible module.
- Deep module = good abstraction: most complexity hidden, little for the
  user to carry.
- Deep is about the ratio of functionality to interface size. It does not
  mean "big" or "long".

4.5 Shallow modules
- A shallow module has an interface that is complicated relative to the
  functionality it provides.
- Example:
    void addNullValueForAttribute(Map data, String attribute) {
      data.put(attribute, null);
    }
  The interface is no simpler than the implementation. It hides nothing
  and only adds another name to learn.
- RED FLAG: Shallow Module. The benefit (not having to know how it works)
  is cancelled by the cost of learning and using its interface.
- Shallow modules are often created by following rules like "keep classes
  small" or "keep methods very short".

4.6 Classitis
- Classitis: the mistaken belief that classes should be small, which leads
  to a large number of shallow classes.
- Each small class looks harmless, but the interface costs add up, and the
  complexity moves into the connections between the classes.
- Example (Java I/O): reading an object from a file needs FileInputStream,
  BufferedInputStream and ObjectInputStream. Buffering is not the default,
  so forgetting BufferedInputStream silently hurts performance. The common
  case should be the easy case.
- Small does not mean good.

CONCLUSION
Separating the interface from the implementation lets us hide complexity.
Users only need to understand the abstraction the interface gives them. The
most important goal when designing classes and other modules is to make
them deep: simple interfaces for the common use cases, but still a lot of
functionality. This hides the maximum amount of complexity.

MEMORY HOOKS
- "Small door, big room": interface = door, implementation = room.
- Interface = cost, functionality = benefit. Deep = high benefit for low
  cost.
- Shallow module = a wrapper that hides nothing.
- Test: "Does this module save the caller from learning something?" If
  not, it is shallow.
- Blank-page drill: tomorrow, write 4.1 to 4.6 as one line each without
  looking, then compare with the notes above.

EXAMPLE (required)
Flutter:

  // DEEP: one simple call. It hides HTTP, JSON, auth headers, retry,
  // caching and offline fallback.
  Future<List<Trip>> getTrips();

  // SHALLOW: the interface is as complicated as the implementation.
  class DateFormatterWrapper {
    String format(DateTime d) => DateFormat('dd/MM/yyyy').format(d);
  }
  // The caller learns a new class and gets nothing in return. Either call
  // DateFormat directly, or make the helper deeper (locale, null handling,
  // "Today" / "2 days ago") so it earns its interface.

WHAT I FIXED AFTER REVIEW
- Interfaces do not remove dependencies. They limit the dependency to the
  interface, so a small, stable interface means a small dependency.
- An interface is more than method signatures. The informal rules (order
  of calls, side effects, assumptions) are part of it too.
- Deep does not mean big or long. It is the ratio of hidden functionality
  to interface size.
- Small classes are not automatically good. Many tiny classes is classitis.
- Do not hide everything. Hiding an important detail is a false
  abstraction.
- "Module" is not only a class. Methods, services and subsystems count.

STILL CONFUSING (required)
(Harsh: write 1 real question here. Example to consider: "When is a larger
interface justified, for example a class with many methods?")

REAL LIFE USES
- Repositories and services: one simple method per use case, everything
  else hidden inside.
- A pub.dev or npm package: a few well-named public entry points, with the
  internals kept private (not exported).
- Before creating a class, ask what it hides. If it only forwards calls,
  skip it.
- Code review checklist: shallow wrappers, comments saying "call A before
  B", many tiny classes.
- Give sensible defaults (like buffering by default) so the common case
  needs no setup.

RECALL QUESTIONS (answer from memory first, then check below)
1. What is modular design and what is its goal?
2. Why can't modules be fully independent, and how do we keep the
   dependencies small?
3. What are the formal and informal parts of an interface? Which is
   more dangerous?
4. What is an abstraction? What are the two ways it can go wrong?
5. Draw the rectangle for a deep module. What do the area and the top
   edge mean?
6. Give two examples of deep modules.
7. What is a shallow module and why is it a red flag?
8. What is classitis? Give the Java I/O example.
9. What is the most important goal when designing classes and modules?

ANSWERS (cover this until you have tried)
1. Splitting a system into relatively independent modules, so a developer
   only handles a small part of the complexity at a time.
2. Modules must call each other and share things, so dependencies always
   exist. We separate interface from implementation so that others depend
   only on the small interface.
3. Formal: signatures, types, exceptions (checked by the language).
   Informal: behavior, side effects, ordering, assumptions (only in
   comments). The informal part, because it is easy to miss.
4. A simplified view that leaves out unimportant details. It fails by
   including unimportant details (too complex) or leaving out important
   ones (false abstraction, obscurity).
5. Area = functionality (benefit). Top edge = interface (cost). Deep =
   short top edge, large area.
6. Unix file I/O (open, read, write, lseek, close) and a garbage
   collector (no interface).
7. An interface that is complicated relative to its functionality. It
   hides little, so its interface cost cancels its benefit.
8. Believing classes should be small, which creates many shallow classes.
   Java I/O needs FileInputStream + BufferedInputStream +
   ObjectInputStream, and buffering is not the default.
9. Make modules deep: simple interfaces for the common cases, with a lot
   of functionality behind them.

REVIEW ON: 09/12/2026 (+1) | 11/12/2026 (+3) | 15/12/2026 (+7) | 29/12/2026 (+21)
==================================================
```
