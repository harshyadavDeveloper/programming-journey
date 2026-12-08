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

==================================================
DAY: Monday | DATE: 07/12/2026 | CHAPTER 02: The Nature of Complexity
==================================================

IN MY OWN WORDS (required)
Complexity is anything related to the structure of a software system that
makes it harder to understand and modify. It shows up as 3 symptoms:

1. Change amplification: a simple change needs edits in many places.
   Example: a website shows a banner on every page and the background
   color is defined separately on each page. Changing the color means
   editing every page by hand, which is very slow and easy to get wrong.

2. Cognitive load: how much a developer must know to complete a task.
   More to know means more time spent collecting information and more
   chances for bugs. Example: a C function allocates memory and returns a
   pointer, and the caller must free it. If the caller forgets, there is a
   memory leak. If the system frees it automatically, the load drops.

3. Unknown unknowns: it is not obvious which code must change, or what
   I need to know, to finish a task. This is the worst symptom, because
   I only find out when something breaks, which may be too late.
   Example: the banner color now lives in one central variable, but some
   pages define their own shade locally. After I change the variable,
   those pages look wrong and I only notice by looking at the site.

Lines of code are not a measure of complexity. If 15 lines and 60 lines do
the same thing, but nobody can understand the 15 and everyone understands
the 60, then the 15 lines are the more complex code and the 60 lines are
easier to change.

The two causes of complexity are dependencies and obscurity:

- Dependencies: a piece of code cannot be understood or changed on its
  own, because other code must be understood or changed with it.
- Obscurity: important information is not obvious (vague names, hidden
  links between pieces, missing documentation), so I cannot see what I
  need to know.

KEY IDEAS (one line each)

- Complexity = anything in the structure that makes software hard to
  understand and modify.
- Symptoms: change amplification, cognitive load, unknown unknowns.
- Unknown unknowns are the worst: I do not know what I do not know.
- Fewer lines is not the same as simpler. Understandability is the test.
- Causes: dependencies and obscurity.
- Dependencies lead to change amplification and cognitive load.
- Obscurity leads to unknown unknowns and cognitive load.

EXAMPLE (required)
Flutter versions of the 3 symptoms:

// Change amplification: the same color repeated in 40 files.
Container(color: Color(0xFF1E88E5))
// Fix: one place, read from the theme.
Container(color: Theme.of(context).colorScheme.primary)

// Cognitive load: I must remember to dispose, or I leak.
final controller = TextEditingController();
// ...forget controller.dispose() and it leaks.

// Unknown unknown: one screen hardcodes its own near-identical blue.
Container(color: Color(0xFF1976D2))
// Changing the theme will not update this screen, and nothing warns me.

WHAT I FIXED AFTER REVIEW

- Good point on lines of code: complexity is about how hard code is to
  understand and change, not how big it is.
- Complexity is judged by the reader, not the writer. If other developers
  find my code hard to understand, it is complex, even if it feels simple
  to me.
- Complexity matters most in code that is read and changed often, because
  that is where the cost is paid again and again.
- Complexity builds up slowly, one small dependency or obscurity at a time,
  so small shortcuts matter.
- Change amplification is tedious, not impossible. The key difference from
  unknown unknowns is that with change amplification I at least KNOW what
  to change.
- Cognitive load is not only time spent. It is how much I must hold in my
  head, which also raises the risk of mistakes.
- I had no definition for the two causes. Added above (one line each).

STILL CONFUSING (required)
(Harsh: write 1 real question here. Example to consider: "Dependencies can
never be removed fully, so how do I decide how many are acceptable?")

REAL LIFE USES

- Use ThemeData and design tokens instead of hardcoded colors and sizes.
- Wrap resources that need cleanup (controllers, streams) so callers cannot
  forget to dispose them.
- Review my code by asking "what would someone new have to know to change
  this?" That question measures cognitive load.
- Search for hardcoded copies of a value before changing it, to catch
  unknown unknowns early.

RECALL QUESTIONS (answer from memory first, then check below)

1. How does the book define complexity?
2. What are the 3 symptoms of complexity?
3. Why are unknown unknowns the worst symptom?
4. Is fewer lines of code always simpler? Why or why not?
5. What are the 2 causes of complexity, in one line each?
6. Which cause leads to which symptoms?
7. Who decides whether code is complex, the writer or the reader?

ANSWERS (cover this until you have tried)

1. Anything related to the structure of a system that makes it harder to
   understand and modify.
2. Change amplification, cognitive load, unknown unknowns.
3. I do not know what to change or what I need to know, so I find the
   problem only after it breaks.
4. No. Code that nobody can understand is more complex than longer code
   that everyone can follow.
5. Dependencies: code that cannot be understood or changed alone.
   Obscurity: important information is not obvious.
6. Dependencies lead to change amplification and cognitive load. Obscurity
   leads to unknown unknowns and cognitive load.
7. The reader. If other developers find it hard, it is complex.

# REVIEW ON: 08/12/2026 (+1) | 10/12/2026 (+3) | 14/12/2026 (+7) | 28/12/2026 (+21)

==================================================
DAY: Tuesday | DATE: 08/12/2026 | CHAPTER 03: Working Code Isn't Enough (Strategic vs. Tactical Programming)
==================================================

IN MY OWN WORDS (required)
There are two mindsets in programming: tactical and strategic.

Tactical programming: the main goal is to get the current task working as
fast as possible. It is short-sighted. Most developers (including me) work
this way by default. Each quick fix looks harmless, but every shortcut adds
a little complexity, and the complexity piles up.

Tactical tornado: a developer who produces code much faster than everyone
else, but all of it is tactical. Managers see a hero. The people who later
clean up the mess are seen as slow, even though they are the ones keeping
the project healthy.

Strategic programming: I realize that working code is not enough. The
primary goal is a great system design, and working code is a by-product of
that. Good design makes future features faster to build. It is like money:
tactical is borrowing (easier now, I pay more interest later) and strategic
is investing (I spend a bit now and get benefits later). The author admits
there is no scale to measure the profit and loss of the two approaches, so
the argument is based on experience, not proof.

Strategic programming means not introducing unnecessary complexity, and
spending a small, steady part of the time on design: about 10-20% of
development time. That is small enough not to threaten deadlines, and it
pays back by making the next features easier to build.

KEY IDEAS (one line each)

- Working code is not enough. Design quality is the real goal.
- Tactical = finish the task fast. Strategic = invest in design.
- Tactical tornado = fast, hero to managers, leaves a trail of mess.
- Invest about 10-20% of development time in design, continuously.
- Tactical shortcuts add up. Complexity grows one "just this once" at a time.

EXAMPLE (required)
Tactical (patch it where I am working, copy it to the next screen):

// trip_details_screen.dart
if (trip.status == 'cancelled' && !user.isAgent) { disableEdit(); }
// ...the same rule is pasted into 4 other screens.

Strategic (spend 15 extra minutes to put the rule in one place):

// trip.dart
bool canBeEditedBy(User user) =>
status != 'cancelled' || user.isAgent;

// every screen
if (!trip.canBeEditedBy(user)) { disableEdit(); }

The strategic version cost a little more today. When the rule changes, I
edit one place instead of five (no change amplification).

STARTUPS AND INVESTMENT (short note)

- Startups feel the most pressure to be tactical: ship fast, get users,
  worry about quality later.
- The book argues that this is a trap. Messy code slows the team down once
  the product grows, and good engineers do not want to work in a mess.
- Strategic companies are used as the counter-example (the book mentions
  Google and VMware as companies with strong design culture), and the
  Facebook "move fast and break things" culture is used as the tactical one.
- Takeaway: a clean codebase is a long-term advantage, and it is cheaper to
  start investing early than to clean up later, when the mess is large.
- (Check the exact examples against my copy of the book before relying on
  them.)

WHAT I FIXED AFTER REVIEW

- Tactical programming does not mean "no planning is possible". It means
  the focus is only on finishing the task, so design is ignored. The fix is
  a change of mindset, not more planning meetings.
- Strategic programming is NOT a big upfront design (that is waterfall
  again). It is small, continuous investments, made with every task.
- The 10-20% is a continuing habit, not a one-time cost. The payoff comes
  within months, not years.
- The borrowing and interest idea is the well-known "technical debt"
  metaphor. The author's own framing is investment vs shortcuts.
- Do not go too far the other way. Over-investing (perfect design for code
  that may never change) is also a waste. Aim for small, steady
  improvements.
- Tactical decisions are easy to excuse ("I'll clean it up later", "just
  this once"). In practice the cleanup rarely happens, so it is better to
  make the small investment while I am already in the code.
- The tornado is a person, but the real lesson is about me. I fall into
  tactical mode under deadline pressure, so I should watch for it.

STILL CONFUSING (required)
(Harsh: write 1 real question here. Example to consider: "How do I decide
what counts as a worthwhile design investment versus over-engineering?")

REAL LIFE USES

- Leave the code a little better than I found it in every PR (10-20%).
- Keep refactors in separate commits (refactor:) from features (feat:) so
  the investment is visible in the history.
- When a deadline pushes me to take a shortcut, write a ticket for the fix
  at the same time, so "later" has a place to live.
- Notice tornado behavior in myself: finishing fast but leaving mess that
  teammates must clean.
- Watch for copy-pasted logic across screens. That is the signal to
  centralize it.

RECALL QUESTIONS (answer from memory first, then check below)

1. What is tactical programming, and why is it a problem?
2. What is a tactical tornado, and why do managers like them?
3. What is the primary goal in strategic programming?
4. Why is strategic programming not the same as big upfront design?
5. How much time should be invested in design, and why that amount?
6. What does the author admit about proving strategic is better?
7. Why are startups tempted to be tactical, and what does the book say?

ANSWERS (cover this until you have tried)

1. Focus on finishing the current task quickly. Each shortcut adds
   complexity, and it accumulates.
2. A very fast but fully tactical developer. Managers see output and
   overlook the mess others must clean up.
3. A great design that happens to work. Working code is the by-product.
4. It is a small, continuous investment with every task, not one large
   design phase before building.
5. About 10-20% of development time: small enough to protect deadlines,
   enough to improve design steadily and pay off within months.
6. There is no scale to measure it. The argument comes from experience.
7. Pressure to ship fast. The book says messy code slows teams down later,
   and a strong design culture is a long-term advantage.

# REVIEW ON: 09/12/2026 (+1) | 11/12/2026 (+3) | 15/12/2026 (+7) | 29/12/2026 (+21)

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
