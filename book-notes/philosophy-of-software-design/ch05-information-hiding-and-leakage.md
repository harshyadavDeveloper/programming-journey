==================================================
DAY: Wednesday | DATE: 09/12/2026 | CHAPTER 05: Information Hiding (and Leakage)
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite this in your own words after reading. This draft is built
from the section titles and my review.)

Information hiding is the most important technique for making modules deep.
Each module should own a few design decisions (a file format, a data
structure, a protocol detail). That knowledge lives inside the
implementation and does NOT show up in the interface, so no other module
needs to know it. The opposite is information leakage: one design decision
shows up in several modules, so changing it means editing all of them.
A common cause of leakage is temporal decomposition, where code is split
by the order things happen (read, then process, then write) instead of by
the knowledge each part needs.

SECTION-BY-SECTION NOTES

5.1 Information hiding

- Each module encapsulates a few pieces of knowledge (design decisions).
  The knowledge is in the implementation, not in the interface.
- Examples of hidden knowledge: how data is stored on disk, how a protocol
  is parsed, which data structure is used, how a cache is invalidated.
- Two benefits:
  1. Simpler interface: users know less, so cognitive load goes down.
  2. Easier change: a change to a hidden decision touches ONE module, so
     there is no change amplification.
- Private is not the same as hidden. If a private field is still exposed
  through a getter or setter, then callers depend on it as much as if it
  were public.
- If callers really need some information, expose it in the interface in a
  simple, general form.

  5.2 Information leakage

- Leakage: the same design decision is reflected in more than one module.
  This creates a dependency, because changing the decision means changing
  every module that knows it.
- Leakage through the interface is at least visible. Back-door leakage is
  worse: two modules depend on the same knowledge (such as a file format)
  but nothing in their interfaces shows it.
- RED FLAG: Information Leakage.
- Fixes: (a) merge the modules so the knowledge lives in one place, or
  (b) pull the shared knowledge into a new, deeper module that hides it
  behind a simple interface. Watch out that the new module does not end up
  shallow.

  5.3 Temporal decomposition

- Splitting the code by the order of execution: step 1, then step 2, then
  step 3 each become a separate class or method.
- It causes leakage because steps at different times often need the same
  knowledge. Example: a "read file" class and a "write file" class both
  need to know the file format.
- RED FLAG: Temporal Decomposition.
- Fix: structure by the knowledge needed for a task, not by the time it
  runs. Put reading and writing of the format in the same class.
- Rule: execution order is rarely a good way to divide modules.

  5.4 Example: HTTP server
  (Details from memory of the book. Check against my copy.)

- Design problem: read an HTTP request from a network connection and parse
  it.
- Weak design: one class reads the raw request, another class parses it.
  The reading class must already understand parts of the format (such as
  where the request ends), so the format knowledge leaks into both.
- Better design: one class that reads AND parses the request and hands back
  a request object. The format knowledge lives in one place.

  5.5 Example: too many classes
  (Details from memory of the book. Check against my copy.)

- A design with many small classes, one per step, shares the same
  information across them and each interface adds cost.
- Merging them gives fewer, deeper classes with less leakage, even though
  the merged class is bigger. Small classes are not the goal (Chapter 4,
  classitis).

  5.6 Example: HTTP parameter handling
  (Details from memory of the book. Check against my copy.)

- Idea: callers should ask for what they need (a parameter by name, already
  decoded and converted) instead of receiving a raw internal structure and
  doing the decoding and conversion themselves.
- Returning the raw structure leaks how parameters are stored and encoded
  to every caller.

  5.7 Example: defaults in HTTP responses
  (Details from memory of the book. Check against my copy.)

- A response needs many standard values. The module should provide sensible
  defaults so callers set only what differs.
- Defaults are information hiding: callers who want the common case do not
  need to know the feature exists. The best features are the ones you get
  without knowing about them.

  5.8 Information hiding within a class

- Hiding matters inside a class too. Design private methods and variables
  so each one is used in as few places as possible.
- A variable touched by every method behaves like a global variable inside
  the class. The fewer places that use it, the fewer places it can break.

  5.9 Taking it too far

- Hide information only when it is not needed outside the module.
- If other modules need the information (for performance tuning, error
  handling, diagnosing problems), hiding it forces ugly workarounds. Expose
  it in a simple, general way instead.
- Hiding is a means to reduce complexity, not a goal by itself.

  5.10 Conclusion

- Information hiding and deep modules are closely related. A module that
  hides a lot has a small interface and is deep. A module that hides little
  is usually shallow.
- Leakage is the opposite: it creates dependencies between modules.
- When designing a module, ask what knowledge it should own and keep that
  knowledge out of its interface.

MEMORY HOOKS

- "One decision, one home": each design decision should live in exactly one
  module.
- Leakage test: "If this decision changes, how many files do I edit?"
  More than one means leakage.
- "Split by knowledge, not by timeline."
- Link to Chapter 4: hiding a lot = deep. Hiding little = shallow.
- Blank-page drill: write the 2 benefits of hiding, the 2 red flags, and
  the one rule for avoiding leakage, without looking.

EXAMPLE (required)
Flutter, leakage:

// trip_api.dart
final start = DateFormat('dd-MM-yyyy').parse(json['start']);
// trip_cache.dart
final text = DateFormat('dd-MM-yyyy').format(trip.start);
// The date format is known in two places. Change one and the other
// breaks silently.

// Fix: Trip.fromJson and Trip.toJson own the format. Everyone else
// just uses Trip.

Flutter, private is not hidden:

class Cart {
final List<Item> \_items = [];
List<Item> get items => \_items; // leaks: callers can mutate it
}
// Better:
List<Item> get items => List.unmodifiable(\_items);
void add(Item item) => \_items.add(item);

Flutter, temporal decomposition:

// TripFetcher -> TripDecoder -> TripSaver: each knows the JSON shape.
// Better: one TripRepository that knows the shape and hides the steps.

Flutter, defaults:

Text('Hello') // inherits style from DefaultTextStyle, no setup needed.

Flutter, too far:

// A network layer that hides retries and caching so completely that the
// UI cannot show "offline, showing old data". Fix: expose one simple
// flag such as isStale.

COMMON MISTAKES TO AVOID

- Thinking "private" means "hidden".
- Dividing code by the order of steps instead of by the knowledge needed.
- Creating many small classes that all share the same information.
- Hiding information that other modules really need.
- Avoiding merging classes because "big classes are bad".
  (Harsh: after writing your own summary, add what you got wrong here.)

STILL CONFUSING (required)
(Harsh: write 1 real question here. Example to consider: "How do I tell
whether information is needed outside a module or should be hidden?")

REAL LIFE USES

- Keep JSON keys, date formats and API shapes inside model or repository
  classes only.
- Return unmodifiable collections or domain methods instead of raw
  internal lists and maps.
- In code review, ask: "if this format or rule changes, how many files do
  we touch?"
- Prefer sensible defaults on widgets, helpers and package APIs so the
  common case needs no configuration.
- Keep instance variables of a State class to the few methods that really
  need them.

RECALL QUESTIONS (answer from memory first, then check below)

1. What is information hiding and why is it the key to deep modules?
2. What are its two benefits?
3. Is making a field private the same as hiding information? Why not?
4. What is information leakage? Which kind is worse, and why?
5. What is temporal decomposition and why does it cause leakage?
6. In the HTTP server example, what was the leak and what was the fix?
7. Why can "too many classes" make leakage worse?
8. Why are defaults a form of information hiding?
9. When is information hiding taken too far?

ANSWERS (cover this until you have tried)

1. Each module owns some design decisions inside its implementation and
   keeps them out of its interface. That gives a small interface with a
   lot hidden behind it, which is a deep module.
2. Simpler interface (less to know) and easier change (a decision change
   touches only one module).
3. No. A private field can still be exposed through a getter or setter,
   and then callers depend on it just like a public one.
4. The same design decision appears in several modules. Back-door leakage
   (not visible in any interface) is worse because nothing warns you about
   the dependency.
5. Splitting code by the order of execution. Steps that run at different
   times often need the same knowledge, so it gets copied into each.
6. Reading and parsing were split, so both needed the request format. Fix:
   one class that reads and parses and returns a request object.
7. Each small class needs some of the same information, so the knowledge
   spreads and every extra interface adds cost. Fewer, deeper classes are
   better.
8. With defaults, callers who want the common case never need to learn the
   detail, so the detail stays hidden.
9. When information is needed outside the module (performance, errors,
   diagnosis) and hiding it forces workarounds. Expose it in a simple,
   general way.

# REVIEW ON: 10/12/2026 (+1) | 12/12/2026 (+3) | 16/12/2026 (+7) | 30/12/2026 (+21)
