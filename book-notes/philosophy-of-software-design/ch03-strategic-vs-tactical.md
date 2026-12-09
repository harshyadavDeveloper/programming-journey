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
