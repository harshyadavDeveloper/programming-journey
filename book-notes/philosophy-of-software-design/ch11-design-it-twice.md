```text
==================================================
DAY: Monday | DATE: 14/12/2026 | CHAPTER 11: Design it Twice
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Draft from memory of the chapter.)
Software design is hard, and the first idea is rarely the best one. For
every major decision (a module split, a class interface, even an important
name), sketch at least two really different approaches, compare their pros
and cons, then pick the best or combine them. It costs an hour or two and
saves days of rework.

KEY POINTS
- Make the options radically different, not small variations of one idea.
- Compare them on: simplicity of the interface, ease of use for callers,
  generality, performance, and how hard they are to implement.
- Do it even when you are sure of the first idea. You learn why it is good
  by seeing what the alternatives lack.
- If every option looks bad, you still learn what makes a design good.
- Strong engineers are the most tempted to skip it, because their first
  idea usually works. That is exactly how they stop improving.
- Cannot think of a second option? Try harder, or ask a teammate.
- It builds design skill: over time you spot good designs faster.

MEMORY HOOKS
- "First idea is a draft, not a decision."
- Two designs, list pros and cons, then choose.

EXAMPLE (required)
  // Package API, option A: top-level function with many options
  formatDate(date, style: Style.relative, locale: 'en');
  // Option B: a configured object created once, reused everywhere
  final fmt = DateFormatter(style: Style.relative, locale: 'en');
  fmt.format(date);
  // Compare: which interface is simpler for the common case, which hides
  // more, which is easier to change later? Then choose, or combine.

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. how much time
is worth spending on this for small decisions.)

RECALL QUESTIONS (answer from memory first, then check below)
1. What does "design it twice" mean?
2. Why should the alternatives be radically different?
3. What criteria do you compare them on?
4. Why do experienced engineers skip it, and why is that a mistake?

ANSWERS (cover this until you have tried)
1. Sketch at least two approaches for each important decision, compare
   them, then choose or combine.
2. Small variations teach nothing new. Different ideas expose trade-offs.
3. Interface simplicity, ease of use, generality, performance, effort.
4. Their first idea usually works, so they skip it. They stop learning and
   miss better designs.

REVIEW ON: 15/12/2026 (+1) | 17/12/2026 (+3) | 21/12/2026 (+7) | 04/01/2027 (+21)
==================================================
```
