```text
==================================================
DAY: Friday | DATE: 18/12/2026 | CHAPTER 16: Modifying Existing Code
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Draft from the section titles and my memory.)
Most real work is changing code that already exists, and the same design
rules apply. Do not just make the smallest change that works. Ask how the
design would look if I had known this requirement from the start, and move
the code toward that. Keep comments accurate by placing them next to the
code, writing each decision once, putting design knowledge in code (not the
commit log), and checking the diff before every commit.

SECTION NOTES
16.1 Stay strategic: a tactical patch ("smallest change that works") adds
     complexity every time. Aim to leave the design as good as if the new
     feature had been planned from the start, or better. Do not go to the
     other extreme and rewrite everything for a tiny change.
16.2 Keep comments near the code: the farther a comment is from the code it
     describes, the less likely it gets updated. Put it right at the
     declaration or the block it explains.
16.3 Comments belong in the code, not the commit log: the commit log is
     where people rarely look. A commit message can say what changed, but
     anything a future reader of the code needs goes in a code comment.
16.4 Avoid duplication: document each design decision exactly once. Repeats
     drift out of sync. If it is already documented elsewhere, add a
     reference instead of copying it.
16.5 Check the diffs: before committing, scan the diff and ask whether any
     comment needs an update. Cheap and effective.
16.6 Higher-level comments are easier to maintain: they describe what and
     why, so small code changes rarely make them wrong. Low-level detail
     comments go stale faster.

MEMORY HOOKS
- Leave the design better than I found it.
- Comments: near the code, written once, kept in code, checked in the diff.
- Prefer higher-level comments: they age better.

EXAMPLE (required)
  // Tactical patch: one more special case
  if (trip.status == 'cancelled' && user.isAgent && !trip.isLocked) {...}
  // Strategic: ask "how would I design this if I had known from the start?"
  // -> one method, trip.canBeEditedBy(user), and callers use it.
  // Commit log vs code:
  // BAD: only the commit says "null check, API returns null on weekends"
  // GOOD: a comment above the check explains the API behavior.
  // Habit: git diff, then ask "does any comment need updating?"

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. how big a
refactor is acceptable inside a small bug fix.)

RECALL QUESTIONS (answer from memory first, then check below)
1. What does "stay strategic" mean when modifying code?
2. Why keep comments near the code?
3. Why shouldn't design information live only in the commit log?
4. What should you do when something is already documented elsewhere?
5. Why are higher-level comments easier to maintain?

ANSWERS (cover this until you have tried)
1. Leave the design as good as if the change had been planned from the
   start. Do not just patch with the smallest change.
2. Distant comments get forgotten and go out of date.
3. People rarely read the commit log, so the knowledge gets lost.
4. Add a reference instead of duplicating it.
5. They describe what and why, so small code changes rarely invalidate
   them.

REVIEW ON: 19/12/2026 (+1) | 21/12/2026 (+3) | 25/12/2026 (+7) | 08/01/2027 (+21)
==================================================
```