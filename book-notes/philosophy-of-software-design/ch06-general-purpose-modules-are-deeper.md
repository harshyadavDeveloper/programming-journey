==================================================
DAY: Thursday | DATE: 10/12/2026 | CHAPTER 06: General-Purpose Modules are Deeper
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Editor details in 6.2, 6.3, 6.7: check book.)
Make classes SOMEWHAT general-purpose: build for today's needs, but give
the interface a general shape so it serves many uses. General interfaces
are simpler, hide more and make modules deeper. Keep specialized code in
separate layers, and design the normal case so special cases disappear.

SECTION NOTES
6.1 "Somewhat general": functionality for today's needs, interface general
enough for many uses. Not speculative over-engineering, not one-off.
6.2 Editor text class, special-purpose: methods like backspace(cursor) and
delete(cursor) mirror UI features, so the text class knows the UI.
6.3 General API instead: insert(pos, text), delete(start, end),
changePosition(pos, n). Fewer methods. Backspace = delete(cur-1, cur).
6.4 Generality hides more: the text class knows nothing about keys or
selection, so UI knowledge stays in the UI class.
6.5 Ask yourself: (1) simplest interface that covers all current needs?
(2) in how many situations will this method be used? One = too special.
(3) easy to use for today's needs? If not, I went too general.
6.6 Push specialization up (app/UI layer) or down (device drivers behind a
general interface). The middle layer stays general.
6.7 Undo is a special feature. Build it above the general insert/delete
API (a history layer), not inside the text class.
6.8 Special cases add ifs and bugs. Design the normal case to cover them:
a selection always exists, "no selection" is just start == end.
6.9 Unnecessary specialization adds complexity. Separate it from general
code: deeper classes, better hiding, simpler and more obvious code.

MEMORY HOOKS

- Test: "How many situations use this method?" One means too specialized.
- Specialization goes to the edges (top or bottom), never the middle.

EXAMPLE (required)
void showTripCancelledBanner(); // special: one screen only
void showBanner(String msg, {BannerType type = BannerType.info}); // general
final selection = Selection(start, end); // empty when start == end,
// so no (if (selection != null)) checks everywhere

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. how general
is too general?)

RECALL QUESTIONS (answer from memory first, then check below)

1. What does "somewhat general-purpose" mean?
2. Why are insert/delete better than backspace/delete-key methods?
3. What are the three questions to ask yourself?
4. Where does specialization belong?
5. How do you remove a special case? Give the selection example.

ANSWERS (cover this until you have tried)

1. Built for current needs, with an interface general enough for many uses.
2. Fewer methods, no UI knowledge in the text class, so it is deeper.
3. Simplest interface? How many uses? Easy to use for today's needs?
4. Pushed up into the app/UI layer or down into drivers, not the middle.
5. Design the normal case to cover it: the selection always exists, and an
   empty selection means start == end.

# REVIEW ON: 11/12/2026 (+1) | 13/12/2026 (+3) | 17/12/2026 (+7) | 31/12/2026 (+21)
