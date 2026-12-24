// SOLID 5/5: Dependency Inversion Principle (DIP)
// High-level code should not depend on low-level code.
// BOTH should depend on abstractions.
// Run: dart run dip.dart

// ---------------------------------------------------------------
// BAD: the high-level ViewModel is welded to a low-level Firebase class
// ---------------------------------------------------------------
class FirebaseAuthService {
  // low-level detail
  String? signIn(String email, String password) {
    print('Firebase sign-in: $email');
    return 'firebase-token';
  }
}

class BadLoginViewModel {
  // high-level logic
  final FirebaseAuthService _auth = FirebaseAuthService(); // hard-wired

  String? login(String email, String password) => _auth.signIn(email, password);
  // Switching provider or testing without a network means editing this class.
}

// ---------------------------------------------------------------
// GOOD: both sides depend on an abstraction the high-level code owns
// ---------------------------------------------------------------
abstract interface class AuthRepository {
  // named in business terms, not Firebase terms
  String? signIn(String email, String password);
}

class FirebaseAuthRepository implements AuthRepository {
  @override
  String? signIn(String email, String password) {
    print('Firebase sign-in: $email');
    return 'firebase-token';
  }
}

class FakeAuthRepository implements AuthRepository {
  // for tests: no network
  @override
  String? signIn(String email, String password) => 'fake-token';
}

class LoginViewModel {
  final AuthRepository _auth; // depends on the abstraction only
  LoginViewModel(this._auth); // dependency passed in (constructor injection)

  String? login(String email, String password) => _auth.signIn(email, password);
}

void main() {
  print('--- BAD ---');
  print(BadLoginViewModel().login('a@b.com', 'pw'));

  print('\n--- GOOD ---');
  print(LoginViewModel(FirebaseAuthRepository()).login('a@b.com', 'pw'));
  print(LoginViewModel(FakeAuthRepository()).login('a@b.com', 'pw')); // test
}
