// Singleton (Creational pattern)
// Run: dart run singleton.dart
//
// Idea: exactly ONE instance of a class, with one shared way to reach it.

import 'dart:isolate';

// ---------------------------------------------------------------
// BAD: a plain class. Every `PlainLogger()` is a NEW object with its own state.
// ---------------------------------------------------------------
class PlainLogger {
  final List<String> logs = [];
  void log(String message) => logs.add(message);
}

// ---------------------------------------------------------------
// The contract, so code can depend on an abstraction (see the DIP note)
// ---------------------------------------------------------------
abstract interface class Logger {
  void log(String message);
}

// ---------------------------------------------------------------
// SINGLETON
// ---------------------------------------------------------------
class AppLogger implements Logger {
  // 1. private constructor: nobody outside can call it
  AppLogger._internal() {
    print('  (AppLogger created, this prints only once)');
  }

  // 2. the one instance, stored in a private static field.
  //    Dart creates static fields LAZILY, on first access.
  static final AppLogger _instance = AppLogger._internal();

  // 3. public access point. A `factory` constructor may return an existing
  //    object, so `AppLogger()` always hands back the same one.
  //    (Book style would be: static AppLogger getInstance() => _instance;)
  factory AppLogger() => _instance;

  final List<String> _logs = [];
  int get count => _logs.length;

  @override
  void log(String message) {
    _logs.add(message);
    print('[LOG] $message');
  }
}

// ---------------------------------------------------------------
// PROBLEM: hard-wired global access makes testing painful
// ---------------------------------------------------------------
class BadCheckout {
  void pay() => AppLogger().log('payment started'); // can't swap it in a test
}

// FIX: still ONE shared instance, but it is passed in (Dependency Inversion)
class GoodCheckout {
  final Logger logger;
  GoodCheckout(this.logger);

  void pay() => logger.log('payment started');
}

class FakeLogger implements Logger {
  final List<String> messages = [];

  @override
  void log(String message) => messages.add(message);
}

Future<void> main() async {
  print('--- BAD: two plain loggers, two separate histories ---');
  final a = PlainLogger();
  final b = PlainLogger();
  a.log('app started');
  print('a has ${a.logs.length}, b has ${b.logs.length}'); // 1 and 0

  print('\n--- SINGLETON: same object every time ---');
  print(identical(AppLogger(), AppLogger())); // true
  AppLogger().log('app started');
  AppLogger().log('user logged in');
  print('shared count: ${AppLogger().count}'); // 2

  print('\n--- TESTABILITY ---');
  BadCheckout().pay(); // always writes through the real AppLogger

  final fake = FakeLogger();
  GoodCheckout(fake).pay(); // a test injects a fake
  print('fake saw: ${fake.messages}');

  GoodCheckout(AppLogger()).pay(); // production injects the singleton

  print('\n--- DART GOTCHA: one singleton PER ISOLATE ---');
  // Isolates do not share memory, so a new isolate builds its own AppLogger.
  final countInOtherIsolate = await Isolate.run(() => AppLogger().count);
  print(
    'main isolate: ${AppLogger().count}, other isolate: $countInOtherIsolate',
  );
  // expected: main isolate 4, other isolate 0
}
