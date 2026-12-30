// Builder (Creational pattern)
// Run: dart run builder.dart
//
// Part A: a fluent Builder that fixes a "many parameters" constructor
// Part B: Builder + Director, same steps producing DIFFERENT representations

// ===============================================================
// PART A: telescoping constructor vs Builder
// ===============================================================

// BAD: a long positional constructor. What does each value mean?
class BadPizza {
  final String size;
  final bool cheese;
  final bool pepperoni;
  final bool mushrooms;
  final String crust;
  BadPizza(this.size, this.cheese, this.pepperoni, this.mushrooms, this.crust);
}
// BadPizza('large', true, false, true, 'thin')   <- unreadable at the call site

// Dart's own answer: named parameters. Often enough, so a Builder is
// needed LESS in Dart than in Java.
class NamedParamPizza {
  final String size;
  final bool cheese;
  final bool pepperoni;
  const NamedParamPizza({
    required this.size,
    this.cheese = false,
    this.pepperoni = false,
  });
}
// NamedParamPizza(size: 'large', cheese: true)   <- readable, no Builder needed

// PRODUCT: private constructor, so only the builder can create it.
class Pizza {
  final String size;
  final String crust;
  final bool cheese;
  final bool pepperoni;
  final bool mushrooms;

  Pizza._(this.size, this.crust, this.cheese, this.pepperoni, this.mushrooms);

  @override
  String toString() =>
      'Pizza($size, $crust crust, cheese: $cheese, '
      'pepperoni: $pepperoni, mushrooms: $mushrooms)';
}

// BUILDER: one method per step; each returns `this` so calls can chain.
class PizzaBuilder {
  String? _size;
  String _crust = 'thin';
  bool _cheese = false;
  bool _pepperoni = false;
  bool _mushrooms = false;

  PizzaBuilder size(String size) {
    _size = size;
    return this;
  }

  PizzaBuilder crust(String crust) {
    _crust = crust;
    return this;
  }

  PizzaBuilder addCheese() {
    _cheese = true;
    return this;
  }

  PizzaBuilder addPepperoni() {
    _pepperoni = true;
    return this;
  }

  PizzaBuilder addMushrooms() {
    _mushrooms = true;
    return this;
  }

  // Final step: validate once, then hand over the finished product.
  Pizza build() {
    final size = _size;
    if (size == null) throw StateError('A pizza needs a size');
    return Pizza._(size, _crust, _cheese, _pepperoni, _mushrooms);
  }
}

// ===============================================================
// PART B: Builder + Director (different representations)
// ===============================================================

// BUILDER INTERFACE: the steps every builder must offer.
// `getResult()` is NOT here: each builder's product can be a different type.
abstract interface class ReportBuilder {
  void reset();
  void addTitle(String title);
  void addRow(String label, String value);
}

class TextReportBuilder implements ReportBuilder {
  final StringBuffer _buffer = StringBuffer();

  @override
  void reset() => _buffer.clear();

  @override
  void addTitle(String title) => _buffer.writeln('== $title ==');

  @override
  void addRow(String label, String value) => _buffer.writeln('$label: $value');

  String getResult() => _buffer.toString();
}

class HtmlReportBuilder implements ReportBuilder {
  final StringBuffer _buffer = StringBuffer();

  @override
  void reset() => _buffer.clear();

  @override
  void addTitle(String title) => _buffer.writeln('<h1>$title</h1>');

  @override
  void addRow(String label, String value) =>
      _buffer.writeln('<p><b>$label</b>: $value</p>');

  String getResult() => _buffer.toString();
}

// DIRECTOR: knows the ORDER of steps, nothing about the output format.
class ReportDirector {
  void buildSalesReport(ReportBuilder builder) {
    builder.reset();
    builder.addTitle('Sales Report');
    builder.addRow('Region', 'South');
    builder.addRow('Total', '1,20,000');
  }
}

void main() {
  print('--- PART A: fluent builder ---');
  final pizza = PizzaBuilder()
      .size('large')
      .crust('thick')
      .addCheese()
      .addMushrooms()
      .build();
  print(pizza);

  try {
    PizzaBuilder().addCheese().build(); // forgot the size
  } catch (e) {
    print('Error: $e'); // build() caught it before a half-made pizza existed
  }

  print('\n--- PART B: same steps, different results ---');
  final director = ReportDirector();

  final text = TextReportBuilder();
  director.buildSalesReport(text);
  print(text.getResult()); // client fetches the result from the BUILDER

  final html = HtmlReportBuilder();
  director.buildSalesReport(html);
  print(html.getResult());
}
