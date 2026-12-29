// Abstract Factory (Creational pattern)
// Run: dart run abstract_factory.dart
//
// Idea: create a FAMILY of related objects (button + text of the SAME theme)
// without the client ever naming the concrete classes.

// ---------------------------------------------------------------
// ABSTRACT PRODUCTS: one interface per product type
// ---------------------------------------------------------------
abstract interface class AppButton {
  String render(String label);
}

abstract interface class AppText {
  String render(String content);
}

// ---------------------------------------------------------------
// CONCRETE PRODUCTS: one family per theme (the matrix:
//   product types (button, text)  x  variants (light, dark))
// ---------------------------------------------------------------
class LightButton implements AppButton {
  @override
  String render(String label) => '[ LIGHT button: $label ]';
}

class LightText implements AppText {
  @override
  String render(String content) => '(light text) $content';
}

class DarkButton implements AppButton {
  @override
  String render(String label) => '[ DARK button: $label ]';
}

class DarkText implements AppText {
  @override
  String render(String content) => '(dark text) $content';
}

// ---------------------------------------------------------------
// BAD: the screen picks each product itself, so mixing is easy
// ---------------------------------------------------------------
class BadLoginScreen {
  final bool dark;
  BadLoginScreen({required this.dark});

  void show() {
    final AppText text = dark ? DarkText() : LightText();
    final AppButton button = dark
        ? LightButton()
        : DarkButton(); // BUG: wrong family
    print(text.render('Welcome back'));
    print(button.render('Login')); // compiles fine, looks broken on screen
  }
}

// ---------------------------------------------------------------
// ABSTRACT FACTORY: one creation method per product type.
// Return types are the ABSTRACT products, never Light/Dark classes.
// ---------------------------------------------------------------
abstract interface class ThemeFactory {
  AppButton createButton();
  AppText createText();
}

// CONCRETE FACTORIES: one per variant; each makes a matching family.
class LightThemeFactory implements ThemeFactory {
  @override
  AppButton createButton() => LightButton();

  @override
  AppText createText() => LightText();
}

class DarkThemeFactory implements ThemeFactory {
  @override
  AppButton createButton() => DarkButton();

  @override
  AppText createText() => DarkText();
}

// CLIENT: knows only the factory and the abstract products.
class LoginScreen {
  final ThemeFactory factory;
  LoginScreen(this.factory);

  void show() {
    final text = factory.createText();
    final button = factory.createButton(); // always the same family as `text`
    print(text.render('Welcome back'));
    print(button.render('Login'));
  }
}

// ---------------------------------------------------------------
// NEW VARIANT later (Open/Closed): add classes only, LoginScreen untouched
// ---------------------------------------------------------------
class HighContrastButton implements AppButton {
  @override
  String render(String label) => '[ HIGH-CONTRAST button: $label ]';
}

class HighContrastText implements AppText {
  @override
  String render(String content) => '(high-contrast text) $content';
}

class HighContrastThemeFactory implements ThemeFactory {
  @override
  AppButton createButton() => HighContrastButton();

  @override
  AppText createText() => HighContrastText();
}

void main() {
  print('--- BAD: each product picked separately ---');
  BadLoginScreen(dark: true).show(); // dark text + LIGHT button

  print('\n--- GOOD: one factory = one consistent family ---');
  const dark = true; // imagine this comes from user settings
  // The ONLY place that decides the family:
  final ThemeFactory factory = dark ? DarkThemeFactory() : LightThemeFactory();
  LoginScreen(factory).show();

  print('\n--- NEW VARIANT: no change to LoginScreen ---');
  LoginScreen(HighContrastThemeFactory()).show();
}
