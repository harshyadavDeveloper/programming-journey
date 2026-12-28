// Factory Method (Creational pattern)
// Run: dart run factory_method.dart
//
// Four steps, from worst to best fit for a "payments" feature:
//   0. BAD            : `new` scattered with if/else everywhere
//   1. SIMPLE FACTORY : one place picks the class from config (Dart factory constructor)
//   2. FACTORY METHOD : a SUBCLASS decides which product to create (the real GoF pattern)

// ---------------------------------------------------------------
// PRODUCT: the common interface every payment provider follows
// ---------------------------------------------------------------
abstract interface class PaymentProvider {
  void pay(double amount);

  // STEP 1: Simple Factory via Dart's `factory` keyword.
  // Same idea as `User.fromJson(...)`: caller never writes `StripeProvider()`.
  factory PaymentProvider.fromConfig(Map<String, dynamic> config) {
    return switch (config['provider']) {
      'stripe' => StripeProvider(),
      'razorpay' => RazorpayProvider(),
      _ => throw ArgumentError('Unknown provider: ${config['provider']}'),
    };
  }
}

class StripeProvider implements PaymentProvider {
  @override
  void pay(double amount) => print('Stripe charged $amount');
}

class RazorpayProvider implements PaymentProvider {
  @override
  void pay(double amount) => print('Razorpay charged $amount');
}

// ---------------------------------------------------------------
// STEP 0 - BAD: every place that takes a payment repeats this
// ---------------------------------------------------------------
class BadCheckout {
  void checkout(double amount, String method) {
    final PaymentProvider provider;
    if (method == 'stripe') {
      provider = StripeProvider();
    } else if (method == 'razorpay') {
      provider = RazorpayProvider();
    } else {
      throw ArgumentError('Unknown provider: $method');
    }
    provider.pay(amount);
    // Add PayPal => edit this if/else here AND in every other place like it.
  }
}

// ---------------------------------------------------------------
// STEP 2 - FACTORY METHOD
// CREATOR: owns the business workflow. It does NOT know which provider it gets.
// ---------------------------------------------------------------
abstract class CheckoutService {
  PaymentProvider createProvider(); // <-- the FACTORY METHOD

  void checkout(double amount) {
    print('Validating cart...');
    final provider = createProvider(); // product comes from the subclass
    provider.pay(amount);
    print('Sending receipt...');
  }
}

// CONCRETE CREATORS: each one only decides WHICH product to make.
class StripeCheckout extends CheckoutService {
  @override
  PaymentProvider createProvider() => StripeProvider();
}

class RazorpayCheckout extends CheckoutService {
  @override
  PaymentProvider createProvider() => RazorpayProvider();
}

// NEW requirement later: add these two classes. CheckoutService is untouched.
class PayPalProvider implements PaymentProvider {
  @override
  void pay(double amount) => print('PayPal charged $amount');
}

class PayPalCheckout extends CheckoutService {
  @override
  PaymentProvider createProvider() => PayPalProvider();
}

void main() {
  print('--- STEP 0: BAD (if/else at every call site) ---');
  BadCheckout().checkout(499, 'razorpay');

  print('\n--- STEP 1: Simple Factory (config picks the class) ---');
  final config = {
    'provider': 'stripe',
  }; // imagine this came from JSON / remote config
  PaymentProvider.fromConfig(config).pay(499);

  print('\n--- STEP 2: Factory Method (subclass picks the class) ---');
  StripeCheckout().checkout(499);
  RazorpayCheckout().checkout(499);
  PayPalCheckout().checkout(499); // added later, no edit to CheckoutService
}
