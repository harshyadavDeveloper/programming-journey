// SOLID 3/5: Liskov Substitution Principle (LSP)
// A subclass object must work anywhere its parent object is expected,
// without breaking the code that uses it.
// Run: dart run lsp.dart

// ---------------------------------------------------------------
// BAD: Penguin IS-A Bird, but cannot honor Bird's promise (fly)
// ---------------------------------------------------------------
class BadBird {
  void fly() => print('flying');
}

class BadEagle extends BadBird {}

class BadPenguin extends BadBird {
  @override
  void fly() => throw UnsupportedError('Penguins cannot fly');
  // Breaks the contract: callers of Bird.fly() never expected an exception.
}

// Client code written against the parent type
void badMakeAllFly(List<BadBird> birds) {
  for (final bird in birds) {
    bird.fly();
  }
}

// ---------------------------------------------------------------
// GOOD: only birds that can fly promise fly()
// ---------------------------------------------------------------
abstract class Bird {
  void eat() => print('eating');
}

abstract class FlyingBird extends Bird {
  void fly();
}

class Eagle extends FlyingBird {
  @override
  void fly() => print('eagle flying');
}

class Penguin extends Bird {
  void swim() => print('penguin swimming');
}

// Client asks for exactly what it needs
void makeAllFly(List<FlyingBird> birds) {
  for (final bird in birds) {
    bird.fly();
  }
}

void main() {
  print('--- BAD ---');
  try {
    badMakeAllFly([BadEagle(), BadPenguin()]);
  } catch (e) {
    print('CRASH: $e'); // substitution broke the client
  }

  print('\n--- GOOD ---');
  makeAllFly([Eagle()]);
  // makeAllFly([Eagle(), Penguin()]); // compile error: caught BEFORE running
  Penguin().swim();
  Penguin().eat(); // penguins still reuse Bird behavior
}
