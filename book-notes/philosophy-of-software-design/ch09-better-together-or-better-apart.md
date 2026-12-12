==================================================
DAY: Saturday | DATE: 12/12/2026 | CHAPTER 09: Better Together Or Better Apart?
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Built from section titles plus public summaries.)
The question: should two pieces of functionality be combined or separated?
The answer is never "always small" or "always big". Choose whichever
structure lowers overall complexity: best information hiding, fewest
dependencies, deepest interfaces. Every split adds interfaces, glue code and
distance between related code, so a split must earn its cost.

SECTION NOTES
9.1 Together if information is shared: an HTTP reader and parser both
needed the request format. Merging them made the code shorter, simpler.
9.2 Together if it simplifies the interface: merging removes the interface
between the pieces and lets one class handle details automatically
(like buffering by default in Java I/O).
9.3 Together to remove duplication: factor repeated code into a method only
if the snippet is long and the new signature stays simple. Otherwise
restructure so the code runs in one place. RED FLAG: Repetition (the
right abstraction has not been found yet).
9.4 Apart: general-purpose vs special-purpose. A general mechanism should
not contain code for one specific use. Move that code to a higher layer.
9.5 Cursor and selection: one object managing both was awkward. Separate
them and share a simple Position class. RED FLAG: Special-General
Mixture (a general mechanism plus use-specific code leaks information).
9.6 Logging class: error logging in a separate class, one shallow method
per error type, each called from one place, added complexity for no
gain. Logging inline at the error site was better.
9.7 Splitting and joining methods: length alone is rarely a reason to
split. Good split: pull out a cleanly separable subtask so neither
method needs the other to be understood. Poor split: several shallow
methods the caller must coordinate. A long method is fine if it is
deep. RED FLAG: Conjoined Methods (cannot understand one without
reading the other).
9.8 Clean Code (Martin) vs this book: Martin favors very short functions and
the "do one thing" rule. Ousterhout says that with no guardrails this
over-splits into shallow, entangled methods. Martin replies that
decomposition exposes concerns and he would over-split and inline later.
9.9 Split or join based on complexity, not on size rules.

MEMORY HOOKS

- Together if: shared knowledge, simpler interface, less duplication.
- Apart if: general code mixed with special code.
- Three red flags: Repetition, Special-General Mixture, Conjoined Methods.
- Test: "Can I understand this method without opening another one?"

EXAMPLE (required)
// Conjoined: build() only works if \_loadUser() ran first and set \_user.
// Fix: one deep method, or a subtask that stands alone:
String formatDuration(Trip t) => ...; // clean, separable
// Special-General Mixture: AppButton with if (screen == 'checkout') {...}
// Fix: a general AppButton; checkout-specific styling lives in checkout.
// Repetition: the same Dio try/catch in 8 repositories -> one ApiClient.

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. how to judge
whether a split is "clean" in my own code.)

RECALL QUESTIONS (answer from memory first, then check below)

1. What is the goal when deciding to join or split code?
2. Name three reasons to bring code together.
3. When is it good to separate? Name the red flag.
4. Name the three red flags from this chapter.
5. When is splitting a method good, and when is it bad?
6. What is the core disagreement with Clean Code?

ANSWERS (cover this until you have tried)

1. Lower overall complexity: best hiding, fewest dependencies, deepest
   interfaces.
2. Shared information, a simpler interface, removing duplication.
3. When general-purpose code is mixed with special-purpose code. Red
   flag: Special-General Mixture.
4. Repetition, Special-General Mixture, Conjoined Methods.
5. Good: extracting a cleanly separable subtask. Bad: several shallow
   methods that depend on each other.
6. Clean Code pushes very short functions; this book says length is not
   the test, depth is, and over-splitting creates shallow, entangled code.

# REVIEW ON: 13/12/2026 (+1) | 15/12/2026 (+3) | 19/12/2026 (+7) | 02/01/2027 (+21)
