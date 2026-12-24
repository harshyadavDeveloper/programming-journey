// SOLID 4/5: Interface Segregation Principle (ISP)
// Clients should not be forced to depend on methods they do not use.
// Run: dart run isp.dart

// ---------------------------------------------------------------
// BAD: one fat interface forces every device to implement everything
// ---------------------------------------------------------------
abstract interface class BadMachine {
  void printDoc(String doc);
  void scanDoc(String doc);
  void faxDoc(String doc);
}

class BadBasicPrinter implements BadMachine {
  @override
  void printDoc(String doc) => print('Printing: $doc');

  // Forced to implement methods it can't support:
  @override
  void scanDoc(String doc) => throw UnsupportedError('Cannot scan');

  @override
  void faxDoc(String doc) => throw UnsupportedError('Cannot fax');
}

// ---------------------------------------------------------------
// GOOD: small interfaces; each class takes only what it can do
// ---------------------------------------------------------------
abstract interface class Printer {
  void printDoc(String doc);
}

abstract interface class Scanner {
  void scanDoc(String doc);
}

abstract interface class FaxSender {
  void faxDoc(String doc);
}

class BasicPrinter implements Printer {
  @override
  void printDoc(String doc) => print('Printing: $doc');
}

class OfficeMachine implements Printer, Scanner, FaxSender {
  @override
  void printDoc(String doc) => print('Printing: $doc');

  @override
  void scanDoc(String doc) => print('Scanning: $doc');

  @override
  void faxDoc(String doc) => print('Faxing: $doc');
}

// Client depends only on the one ability it uses
void printReport(Printer printer) => printer.printDoc('Monthly report');

void main() {
  print('--- BAD ---');
  final bad = BadBasicPrinter();
  bad.printDoc('Report');
  try {
    bad.scanDoc('Report');
  } catch (e) {
    print('CRASH: $e'); // the interface promised a scan it can't deliver
  }

  print('\n--- GOOD ---');
  printReport(BasicPrinter());
  printReport(OfficeMachine());
  // BasicPrinter().scanDoc('x'); // compile error: it never claimed to scan
}
