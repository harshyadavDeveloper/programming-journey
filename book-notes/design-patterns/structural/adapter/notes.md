```
==============================================================
 DAY __  |  02/01/2027  |  ADAPTER  (Structural)
==============================================================
```

## IN MY OWN WORDS

Adapter makes two incompatible classes work with each other. Real life analogy: travelling from the US to Germany, the plug sockets are different from my charger, so I use a plug adapter.

In an app: we fetch stock data in XML and show it in charts. For analytics we install a package, but it only works with JSON. We could use a different package, but that might break something else in the code. So we create an adapter that converts the XML data into JSON.

## PROBLEM IT SOLVES

Two parts of a program have **incompatible interfaces**, and you can't (or don't want to) change either one. You may not have the library's source, or changing it could break other code that relies on it.

**Intent (book)**: allow objects with incompatible interfaces to **collaborate**.

## CORRECTIONS / THINGS TO TIGHTEN

Your understanding is right, and your stock example is the same one the book uses. Refinements:

1. **Adapter is about interfaces, not only data.** Converting XML to JSON is one common job. An adapter also translates method names, parameters and call order. In `adapter.dart` the client calls `averagePrice(xml)` while the library offers `averagePriceFromJson(json)`.
2. **What wraps what**: the adapter **implements the interface your code expects** and **wraps the service** (the JSON library). Your existing code keeps calling its own interface and never knows an adapter exists.
3. **Your reasoning about not switching packages is exactly the point.** Changing the library or swapping it may break other code. The adapter isolates the mismatch in **one class**.
4. **Object adapter vs class adapter.** The version here wraps the service in a field (composition) and is called an _object adapter_. A _class adapter_ inherits from both sides using multiple inheritance, which Dart doesn't have. In Dart you almost always write the object adapter.
5. **Two-way adapters** are possible: one that converts in both directions so either side can use the other.
6. **Adapter vs look-alikes** (they all wrap an object):
   - **Adapter**: _changes_ the interface of what it wraps.
   - **Decorator**: same interface, _adds_ behavior.
   - **Proxy**: same interface, _controls access_.
   - **Facade**: a _new, simpler_ interface for a whole subsystem. An Adapter usually wraps just one object.
7. **You have already used it.** Wrapping a payment SDK behind your own `PaymentGateway` interface (from the design principles note) is an adapter, with the SDK as the service.

## STRUCTURE

```mermaid
classDiagram
    class XmlAnalytics {
        <<interface>>
        +averagePrice(xml) double
    }
    class JsonAnalyticsLibrary {
        +averagePriceFromJson(json) double
    }
    StockDashboard --> XmlAnalytics : uses
    XmlToJsonAdapter ..|> XmlAnalytics
    XmlToJsonAdapter --> JsonAnalyticsLibrary : wraps
```

| Role             | In the example                                          |
| ---------------- | ------------------------------------------------------- |
| Client           | `StockDashboard` (existing code, unchanged)             |
| Client interface | `XmlAnalytics` (what our code expects)                  |
| Service          | `JsonAnalyticsLibrary` (third party, JSON only)         |
| Adapter          | `XmlToJsonAdapter` (converts data, translates the call) |

## CODE

Full runnable example is in `adapter.dart` (run with `dart run adapter.dart`). It shows the bad version with conversion tangled in the UI, the adapter, and a second library with its own adapter while the dashboard stays unchanged. The heart of the pattern:

```dart
class XmlToJsonAdapter implements XmlAnalytics {   // what my code expects
  final JsonAnalyticsLibrary _library;             // what it wraps
  XmlToJsonAdapter(this._library);

  @override
  double averagePrice(String xml) =>
      _library.averagePriceFromJson(_xmlToJson(xml));   // convert + translate
}
```

## WHEN NOT TO USE

- You own both sides: just change one of them.
- A tiny one-off mismatch: a direct conversion is simpler.
- Adapters piled on adapters: a sign the design needs fixing.
- Pros (book): conversion code is separated from business logic (SRP), new adapters arrive without breaking client code (OCP). Con: more classes, and sometimes changing the service is simpler.

## RELATED PATTERNS

- **Bridge**: designed up front to keep parts independent. Adapter is usually added later, to an existing app, to make incompatible classes work.
- **Decorator / Proxy**: keep the same interface (see the comparison above).
- **Facade**: simplifies a subsystem, rather than converting one interface.
- **Bridge, State, Strategy** (and partly Adapter) have similar structure, all based on composition, but solve different problems.

## WHY

- Third-party code stays untouched.
- The mismatch lives in one place, so a library swap is one new class.
- Business code depends on your own interface, which makes testing easy.

## EXERCISES

1. Write an adapter for a library with `meanOf(Map<String, double> bySymbol)`. What does your `averagePrice(xml)` convert it to?
2. Find an adapter in your own app: an SDK wrapper, or a mapper from API models to app models.
3. In one line each: how does Adapter differ from Decorator and from Facade?
4. Why can't Dart do a class adapter with multiple inheritance, and what do you do instead?

## STILL CONFUSING

- _(fill in after re-reading)_
- Suggested to check: is a `fromJson` model mapper an Adapter, or just a conversion?

## REAL LIFE USES

- **SDK wrappers**: your own `AnalyticsService`, `AuthService` or `PaymentGateway` interface with a `FirebaseAnalyticsAdapter`-style class behind it.
- **Model mappers**: turning API DTOs into app models in the data layer.
- **Dart core**: `Future.asStream()` turns a Future into a Stream so it fits stream-based code.
