```text
==================================================
DAY: Monday | DATE: 14/12/2026 | CHAPTER 10: Define Errors Out Of Existence
==================================================

IN MY OWN WORDS (required)
(Harsh: rewrite in your words. Examples in 10.7 to 10.9 are from memory: check.)
Exception handling is one of the biggest sources of complexity. Throwing is
easy, handling is hard, and every exception widens a module's interface and
adds special cases. So reduce the number of places where exceptions must be
handled. Four tools: define errors out of existence, mask them, aggregate
them, or (rarely) just crash.

SECTION NOTES
10.1 Why exceptions add complexity: they are special cases that break the
     normal flow, are spread across layers, rarely run (so bugs hide) and
     are hard to test. Every throw adds to the interface users must learn.
10.2 Too many exceptions: programmers are taught to detect and throw every
     error. That makes classes shallow and interfaces heavy. Throwing is
     cheap for the author, handling is expensive for everyone else.
10.3 Define errors out of existence: change the semantics so the
     "error" case is simply normal behavior. Then there is nothing to throw
     and nothing to handle.
10.4 Windows file delete: fails if the file is open in a process, so users
     hunt for the process. Unix delete removes the name at once and the data
     goes away when the last user closes it. The delete never fails.
10.5 Java substring: throws if the indexes are out of range. Better
     semantics: return the part of the range that exists (like Python
     slicing), so callers need no checks or try/catch.
10.6 Mask exceptions: handle the problem at a low level so higher levels
     never see it. TCP hides lost packets by retransmitting. This pulls
     complexity downward (Chapter 8) and makes the module deeper.
10.7 Exception aggregation: replace many handlers with one. Let exceptions
     travel up to a single place (for example a request dispatcher) that
     handles them all the same way, such as building one error response.
10.8 Just crash?: for rare errors that are hard or impossible to recover
     from (out of memory, an impossible internal state), print a diagnostic
     and abort. Simpler than writing recovery code that never gets tested.
10.9 Too far: masking or ignoring too much hides information callers
     really need (a network library that hides "server unreachable"). Keep
     important errors visible. This is a judgment call, not a rule.
10.10 Reduce the number of places where exceptions must be handled. Special
     cases of any kind make code harder to understand.

MEMORY HOOKS
- Four tools: Define away, Mask, Aggregate, Crash.
- Throwing is easy, handling is hard.
- Test: "Can I redefine this operation so the error case is normal?"

EXAMPLE (required)
  // Throws RangeError on bad indexes:
  items.sublist(0, n)
  // Defined out of existence: returns what exists, never throws:
  items.take(n).toList()
  // Mask: ApiClient retries transient failures and refreshes tokens.
  // Aggregate: one global error handler (FlutterError.onError /
  // PlatformDispatcher.instance.onError) instead of try/catch everywhere.
  // Too far: catch (e) {}  <- silently swallowing errors

STILL CONFUSING (required): (Harsh: add 1 real question, e.g. how to decide
which errors must stay visible to callers.)

RECALL QUESTIONS (answer from memory first, then check below)
1. Why do exceptions add so much complexity?
2. What does "define errors out of existence" mean?
3. Windows vs Unix file delete: what is the difference?
4. How does the substring example apply the idea?
5. What do masking and aggregation each do? Give an example of each.
6. When is "just crash" acceptable?
7. How can these techniques go too far?

ANSWERS (cover this until you have tried)
1. Special cases spread across layers, rarely run, hard to test, and they
   enlarge every interface that throws.
2. Redefine the operation so the error case is normal, leaving nothing to
   throw or handle.
3. Windows fails on open files. Unix removes the name at once and frees the
   data later, so delete never fails.
4. Return the valid part of the range instead of throwing on bad indexes.
5. Masking: handle it low so callers never see it (TCP retransmits).
   Aggregation: one handler for many exceptions (a top-level dispatcher).
6. Rare errors that are hard to recover from, where recovery code would be
   complex and untested (out of memory, impossible internal state).
7. They can hide errors callers truly need to know. Keep those visible.

REVIEW ON: 15/12/2026 (+1) | 17/12/2026 (+3) | 21/12/2026 (+7) | 04/01/2027 (+21)
==================================================
```
