==================================================
DAY: Friday | DATE: 11/12/2026 | CHAPTER 07: Different Layer, Different Abstraction
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Details in 7.2 to 7.4 are from memory: check.)
Systems are built in layers, and each layer should offer a DIFFERENT
abstraction from the layers above and below it. If adjacent layers look
alike (same methods, same variables passed along), the division of
responsibility is wrong. Fix it by moving work between classes, merging
them, or removing the layer.

SECTION NOTES
7.1 Pass-through method: does little except call another method with the
same or similar signature. RED FLAG. Adds interface without adding
functionality (shallow) and couples both classes. Cause: unclear split
of responsibility. Fixes: let callers use the lower class directly,
redistribute the functionality, or merge the classes.
7.2 Duplicated signatures are OK when each method adds real functionality:
a dispatcher that picks a handler, or many implementations of one
interface (different drivers). Bad only when a method adds nothing.
7.3 Decorator (wrapper that adds features to an object): usually full of
pass-through methods, so it is shallow. Alternatives: put the feature
in the base class, merge it into the code that uses it, merge it into
an existing decorator, or make it a stand-alone class.
7.4 A class's interface should look different from its implementation. If
the interface just mirrors how it works inside, it is probably shallow.
7.5 Pass-through variable: a value handed down through many calls only so
a deep method can use it. Every middle method must know about it and
adding another means editing the whole chain. Fixes: store it in an
object both ends already share; a global (bad: hidden dependency, hard
to test); or best, a context object holding shared state, passed once.
A context can become a grab bag, but it beats the alternatives.
7.6 Each layer should give a different abstraction from its neighbors.
Similar adjacent abstractions mean a class-responsibility problem.

MEMORY HOOKS

- Layer test: does this layer say something different from the one below?
- Only forwarding? Delete it, merge it, or give it real work.
- Prop drilling = pass-through variable. Use a context or provider.

EXAMPLE (required)
// Pass-through: adds a layer, no value
Future<Trip> getTrip(String id) => \_repo.getTrip(id);
// Fix: call the repository directly, or give the layer real work
// (caching, validation, mapping) so it earns its interface.
// Pass-through variable: userId passed Page -> Section -> Card -> Badge
// Fix: InheritedWidget / Provider holding the shared state.

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. when a thin
layer is still worth keeping.)

RECALL QUESTIONS (answer from memory first, then check below)

1. What rule should layers follow?
2. What is a pass-through method? Why a red flag? Three fixes?
3. When is duplicating an interface acceptable?
4. Why are decorators risky? Name two alternatives.
5. What does "interface differs from implementation" mean?
6. What is a pass-through variable? How do you fix it?

ANSWERS (cover this until you have tried)

1. Each layer gives a different abstraction from the layers around it.
2. A method that only forwards to another with a similar signature. It is
   shallow and couples classes. Call the lower class directly, move the
   functionality, or merge the classes.
3. When each method adds real functionality: dispatchers, or several
   implementations of one interface.
4. They tend to be pass-through and shallow. Put the feature in the base
   class, merge into the user, or make a stand-alone class.
5. The interface hides the internal representation. If they match, the
   class is probably shallow.
6. A value threaded through many methods just to reach one. Use a shared
   object or, best, a context object passed once.

# REVIEW ON: 12/12/2026 (+1) | 14/12/2026 (+3) | 18/12/2026 (+7) | 01/01/2027 (+21)
