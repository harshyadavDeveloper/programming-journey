```
==============================================================
 DAY __  |  24/12/2026  |  SOLID 4/5: INTERFACE SEGREGATION PRINCIPLE (ISP)
==============================================================
```

## IN MY OWN WORDS

**Clients shouldn't be forced to depend on methods they do not use.** Make interfaces narrow enough that a class never has to implement behavior it doesn't need.

_(The rule above is from the book. After re-reading, write it in your own words here.)_

## EXAMPLE

One `Machine` interface with `printDoc`, `scanDoc` and `faxDoc` forces a basic printer to implement scanning and faxing, usually by throwing errors. Split it into `Printer`, `Scanner` and `FaxSender`. A basic printer takes only `Printer`, and an office machine takes all three.

```mermaid
classDiagram
    class Printer { <<interface>> }
    class Scanner { <<interface>> }
    class FaxSender { <<interface>> }
    BasicPrinter ..|> Printer
    OfficeMachine ..|> Printer
    OfficeMachine ..|> Scanner
    OfficeMachine ..|> FaxSender
```

## CODE

Full bad + good versions are in `isp.dart` (run with `dart run isp.dart`). The core of the fix:

```dart
class BasicPrinter  implements Printer {}
class OfficeMachine implements Printer, Scanner, FaxSender {}
void printReport(Printer printer) {}   // asks only for what it uses
```

## THINGS TO WATCH

1. **A class can implement many interfaces.** In Dart, `implements A, B, C`. That is why splitting is cheap: classes that need everything just list them all.
2. **Red flags**: methods that throw `UnsupportedError`, or empty method bodies, only to satisfy an interface.
3. **Also helps the client side**: a function taking `Printer` can be tested with a tiny fake that has one method.
4. **Don't over-split.** One-method interfaces everywhere become noise. Group methods that always change and get used together.
5. **Link to LSP**: a fat interface often leads straight to LSP violations, because implementers fake methods they can't support.

## WHY

- Classes depend only on what they use, so unrelated changes don't hit them.
- No fake or empty implementations.
- Smaller interfaces are easier to understand, mock and reuse.

## EXERCISES

1. Split this: `abstract class UserService { login(); logout(); register(); deleteAccount(); sendNewsletter(); }`. Which clients need which part?
2. Add a `GuestPrinter` that can only print and see which interfaces it takes.
3. Find a Flutter class of yours that implements an interface but leaves methods empty. How would you split the interface?

## STILL CONFUSING

- _(fill in after re-reading)_
- Suggested to check: how small is "small enough" for an interface?

## REAL LIFE USES

- **Flutter / Dart**: `Iterable`, `Comparable` and `Disposable`-style interfaces are tiny and focused.
- **Repositories**: separate `Reader` and `Writer` interfaces when a screen only reads data.
- **Auth**: a read-only `CurrentUser` interface for screens that only display the user.