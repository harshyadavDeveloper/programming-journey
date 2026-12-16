```text
==================================================
DAY: Wednesday | DATE: 16/12/2026 | CHAPTER 14: Choosing Names
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Details in 14.1 and 14.6 are from memory: check.)
A name is a tiny abstraction and a form of documentation. A good name makes
code obvious, so a reader's first guess about what it means is right. A bad
name is vague or reused for different things, and that causes bugs. Good
names are precise, consistent, and carry no filler words. Picking names
well takes a little extra time (the investment mindset from Chapter 3) and
saves much more later.

SECTION NOTES
14.1 Bad names cause bugs: in a student file system project one variable
     name was used for both a file block and a disk block, and the two got
     mixed up. Fix: separate, precise names for each.
14.2 Create an image: a name should call up a clear picture of the thing.
     RED FLAG: Vague Name (so broad it fits many things, so it gets misused).
     RED FLAG: Hard to Pick Name (if I cannot find a simple, precise name,
     the underlying design is probably unclear).
14.3 Names should be precise: avoid generic names like data, result, status,
     count. Say what it is. But do not be too specific either: a method
     that works on any range should not be named after one use of it.
14.4 Use names consistently. Three rules:
     (1) always use the common name for a given purpose,
     (2) never use that name for anything else,
     (3) keep the purpose narrow so every variable with that name behaves
         the same way.
14.5 Avoid extra words: if a word adds no information, drop it (fileObject
     becomes file). Keep a word only if it distinguishes something.
14.6 A different opinion (Go style guide): it prefers short names, longer
     only when the use is far from the declaration. Ousterhout accepts the
     scope idea but prefers names that make sense on their own, because
     typing a longer name costs little and a misread costs a lot.
14.7 Careful naming is an investment that makes code more obvious and
     reduces cognitive load.

MEMORY HOOKS
- A name is a small abstraction: precise, consistent, no filler.
- Hard to name = maybe a design problem, not just a naming problem.
- Consistency: same purpose, same name; same name, same purpose.

EXAMPLE (required)
  // Vague:
  final data = await repo.get(); int count; var status;
  // Precise:
  final trips = await repo.getUpcomingTrips();
  int unreadMessageCount; bool isSyncing;
  // Inconsistent: userId here, uid there, customerId elsewhere (same thing)
  // Two meanings, one name: index used for page index AND list index (a bug)
  // Extra words: tripDataObject -> trip

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. when a short
name like i or e is fine.)

RECALL QUESTIONS (answer from memory first, then check below)
1. Why are names a form of documentation?
2. What are the two red flags from 14.2?
3. What is wrong with a name like data or status? What about too specific?
4. State the three rules for consistent naming.
5. What are extra words and how do you spot them?
6. Go style guide vs Ousterhout on name length?

ANSWERS (cover this until you have tried)
1. Precise names make code obvious, so fewer comments are needed.
2. Vague Name, and Hard to Pick Name.
3. It fits too many things, so it is misused. Too specific hides that the
   code is more general than the name suggests.
4. Same purpose, same name. Never reuse the name for another purpose.
   Keep the purpose narrow so all uses behave alike.
5. Words that add no information (fileObject). If removing a word changes
   nothing, remove it.
6. Go: short names, longer when far from the declaration. Ousterhout:
   names should stand on their own, typing cost is small.

REVIEW ON: 17/12/2026 (+1) | 19/12/2026 (+3) | 23/12/2026 (+7) | 06/01/2027 (+21)
==================================================
```
