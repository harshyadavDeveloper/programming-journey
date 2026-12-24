```
==============================================================
 DAY __  |  24/12/2026  |  SOLID 5/5: DEPENDENCY INVERSION PRINCIPLE (DIP)
==============================================================
```

## IN MY OWN WORDS

**High-level classes shouldn't depend on low-level classes. Both should depend on abstractions. Abstractions shouldn't depend on details; details should depend on abstractions.**
- **Low-level**: basic operations (database, network, disk, Firebase).
- **High-level**: business logic that uses the low-level classes.


## EXAMPLE

A `LoginViewModel` (high-level) creates a `FirebaseAuthService` (low-level) inside itself. It can't switch providers or be tested without a network. Introduce an `AuthRepository` interface **owned by the high-level side**. The ViewModel depends on the interface, and `FirebaseAuthRepository` implements it. The dependency arrow is now **inverted**: the low-level class points up at the abstraction.

```mermaid
classDiagram
    class AuthRepository {
        <<interface>>
        +signIn(email, password) String
    }
    LoginViewModel --> AuthRepository
    FirebaseAuthRepository ..|> AuthRepository
    FakeAuthRepository ..|> AuthRepository
```

## CODE

Full bad + good versions are in `dip.dart` (run with `dart run dip.dart`). The core of the fix:

```dart
abstract interface class AuthRepository { String? signIn(String email, String password); }
class LoginViewModel {
  final AuthRepository _auth;       // abstraction, not Firebase
  LoginViewModel(this._auth);
}
```

## STEPS TO APPLY (from the book)

1. Describe what the high-level class needs from the low-level one, **in business terms** (`signIn`, not `firebaseSignInWithEmail`).
2. Put those methods in an interface and make the high-level class depend on it.
3. Make the low-level class implement the interface.

## THINGS TO WATCH

1. **DIP is not Dependency Injection.** DIP is the *principle* (depend on abstractions). DI is a *technique* (pass dependencies in, e.g. through the constructor) that makes DIP easy to follow. Libraries like `get_it` are DI tools.
2. **Name the interface by what the high-level code needs**, not by what the tool offers. If it mirrors Firebase's API, you've only hidden the name.
3. **Where DIP ties in**: it is "program to an interface" from the design principles note, applied to whole layers. It goes hand in hand with OCP: swap implementations without editing the high-level class.
4. **Don't wrap everything.** A stable utility like `DateTime` doesn't need an interface. Use it for things that change or need faking: network, storage, auth, time-sensitive code.

## WHY

- Easy testing: inject a fake with no network or database.
- Swap Firebase for another backend by writing one new class.
- Business logic stays clean and independent of tools and frameworks.

## EXERCISES

1. Rewrite a class of yours that calls `Dio()` or `SharedPreferences` directly so it follows DIP.
2. Write a `FakeAuthRepository` that fails on purpose, and use it to test the error path of the ViewModel.
3. In your own words: which direction do the arrows point before and after DIP?

## STILL CONFUSING

- _(fill in after re-reading)_
- Suggested to check: where should the interface file live, with the high-level code or with the low-level code?

## REAL LIFE USES

- **Clean Architecture**: the domain layer defines repository interfaces and the data layer implements them, which is DIP at architecture scale.
- **Testing**: mocking a repository with `mocktail` only works because the code depends on an interface.
- **Flutter**: injecting services through constructors or `get_it` instead of creating them inside widgets.

## SOLID RECAP

| Letter | Rule in one line | Smell it fixes |
|---|---|---|
| S | One reason to change | a class that does many jobs |
| O | Extend, don't edit | a growing `if/else` on a type |
| L | Subclasses must keep the parent's promises | `throw` or empty overrides |
| I | Small, focused interfaces | forced, fake method implementations |
| D | Depend on abstractions | `new ConcreteClass()` inside business logic |