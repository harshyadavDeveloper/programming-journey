```
==============================================================
 DAY __  |  29/12/2026  |  ABSTRACT FACTORY  (Creational)
==============================================================
```

## IN MY OWN WORDS

Abstract Factory is used to create multiple objects of the same family. Many designs start with Factory Method and then evolve into Abstract Factory.

Example: an app with light mode and dark mode, each needing a text and a button. Light mode needs the light text and the light button, dark mode the dark ones. It is very easy for a developer to get the combination wrong, so an Abstract Factory centralizes creation, follows SRP and follows the Open/Closed principle.

## PROBLEM IT SOLVES

When products come in **families** (button + text of one theme), the client must not mix them (a dark text with a light button). Picking each class by hand everywhere makes that mistake easy.

**Intent (book)**: produce families of related objects **without specifying their concrete classes**.

## CORRECTIONS / THINGS TO TIGHTEN

Your understanding is correct. Refinements:

1. **The factory returns abstract types.** `createButton()` returns `AppButton`, never `LightButton`. That is what keeps the client from knowing any concrete class.
2. **One decision, in one place.** The app picks `LightThemeFactory` or `DarkThemeFactory` once (for example at startup, from settings) and passes that factory object to everything that creates UI. That is the "centralizes" part.
3. **Matrix thinking (from the book)**: list *product types* (button, text) against *variants* (light, dark). Each variant becomes one concrete factory, each product type becomes one creation method.
4. **Factory Method to Abstract Factory is right.** Also, each `createX()` inside an Abstract Factory is itself a factory method, so an Abstract Factory is a **set of factory methods**.
5. **SRP and OCP, with one caveat.** Creation code lives in one place (SRP). A new *variant*, like HighContrast, needs only new classes (OCP). But a new *product type*, like a Slider, means editing the factory interface and **every** concrete factory. That is the pattern's main weakness.
6. **Reality check for Flutter**: for plain light/dark colors, `ThemeData` already does the job and is simpler. Abstract Factory pays off when the family members are **different classes** (a Material set vs a Cupertino set, or real services vs fake services for tests).
7. **Not the same as Factory Method.** Factory Method makes **one** product and uses **inheritance** (a subclass overrides). Abstract Factory makes a **family** and uses **composition** (the client holds a factory object).

## STRUCTURE

```mermaid
classDiagram
    class AppButton { <<interface>> +render(label) }
    class AppText { <<interface>> +render(content) }
    class ThemeFactory {
        <<interface>>
        +createButton() AppButton
        +createText() AppText
    }
    LightButton ..|> AppButton
    DarkButton ..|> AppButton
    LightText ..|> AppText
    DarkText ..|> AppText
    LightThemeFactory ..|> ThemeFactory
    DarkThemeFactory ..|> ThemeFactory
    LoginScreen --> ThemeFactory
    LightThemeFactory ..> LightButton : creates
    LightThemeFactory ..> LightText : creates
    DarkThemeFactory ..> DarkButton : creates
    DarkThemeFactory ..> DarkText : creates
```

| | Button | Text |
|---|---|---|
| Light variant | `LightButton` | `LightText` |
| Dark variant | `DarkButton` | `DarkText` |

Each **row** is made by one concrete factory.

## CODE

Full runnable example (the mix-up bug, the fix and a new HighContrast variant) is in `abstract_factory.dart` (run with `dart run abstract_factory.dart`). The heart of the pattern:

```dart
abstract interface class ThemeFactory {
  AppButton createButton();   // returns the abstract product
  AppText createText();
}
class LoginScreen {
  final ThemeFactory factory;           // knows no Light/Dark class
  LoginScreen(this.factory);
}
```

## FACTORY METHOD vs ABSTRACT FACTORY

| | Factory Method | Abstract Factory |
|---|---|---|
| Creates | one product | a family of related products |
| Mechanism | subclass overrides one method (inheritance) | client holds a factory object (composition) |
| Add a new variant | new creator subclass | new concrete factory + its products |
| Add a new product type | new product class | edit interface and every factory (costly) |

## WHEN NOT TO USE

- Only one variant, and no family to keep consistent.
- Products are not really related, so there is no mix-up risk.
- Product types change often: every new type touches all factories.
- Pros (book): products from one factory always match, less coupling, SRP, OCP. Con: many new interfaces and classes.

## RELATED PATTERNS

- **Factory Method**: Abstract Factory is usually built from a set of factory methods.
- **Facade**: an alternative when you only want to hide how subsystem objects are created.
- **Builder / Prototype**: other creational patterns, and Abstract Factory can use Prototype to make its products.
- Concrete factories are often **Singletons**, though in Dart you can simply create one and pass it down.

## WHY

- The client never mixes families by accident.
- Swapping the whole family is a one-line change at startup.
- New variants arrive as new classes without editing the screens.

## EXERCISES

1. Add a `HighContrast` variant (already in the `.dart`). Count how many existing classes changed.
2. Add an `AppSlider` product type. Count how many files you must edit. What does this tell you about the pattern's weakness?
3. Design an `ApiFactory` with `createApiClient()` and `createLocalDb()` for a real variant and a fake variant (for tests).
4. Why would `ThemeData` be a better fit than Abstract Factory for light/dark colors in Flutter?

## STILL CONFUSING

- _(fill in after re-reading)_
- Suggested to check: when is a family big enough to justify the extra classes?

## REAL LIFE USES

- **Flutter**: no textbook Abstract Factory in the framework. `ThemeData.light()` / `ThemeData.dark()` is the closest idea, a ready-made set of matching styles.
- **Platform UI kits**: one factory for Material widgets and one for Cupertino widgets, so a screen is built from one consistent set.
- **Environments**: real API + real database for production, fake API + in-memory database for tests or demo flavors.