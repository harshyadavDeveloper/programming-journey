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
