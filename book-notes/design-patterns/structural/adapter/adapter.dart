// Adapter (Structural pattern)
// Run: dart run adapter.dart
//
// Scenario: our stock app holds XML data and our code expects an XML-based
// analytics API. The library we want only understands JSON, and we can't change it.
// The Adapter sits in between and translates.

import 'dart:convert';

// ---------------------------------------------------------------
// CLIENT INTERFACE: what OUR code expects to talk to
// ---------------------------------------------------------------
abstract interface class XmlAnalytics {
  double averagePrice(String xml);
}

// ---------------------------------------------------------------
// CLIENT: existing code. It only knows XmlAnalytics.
// ---------------------------------------------------------------
class StockDashboard {
  final XmlAnalytics analytics;
  StockDashboard(this.analytics);

  void showAverage(String xml) =>
      print('Average price: ${analytics.averagePrice(xml).toStringAsFixed(2)}');
}

// ---------------------------------------------------------------
// SERVICE: third-party library. Different method name, JSON input,
// and we can't edit it.
// ---------------------------------------------------------------
class JsonAnalyticsLibrary {
  double averagePriceFromJson(String json) {
    final stocks = jsonDecode(json) as List<dynamic>;
    final prices = stocks.map(
      (s) => (s as Map<String, dynamic>)['price'] as num,
    );
    return prices.reduce((a, b) => a + b) / prices.length;
  }
}

// ---------------------------------------------------------------
// BAD: conversion code tangled into the UI class. Every screen that uses the
// library repeats it, and switching libraries means editing all of them.
// ---------------------------------------------------------------
class BadDashboard {
  final JsonAnalyticsLibrary _library = JsonAnalyticsLibrary();

  void showAverage(String xml) {
    final stocks = RegExp(r'<price>(.*?)</price>')
        .allMatches(xml)
        .map((m) => {'price': double.parse(m.group(1)!)})
        .toList();
    final average = _library.averagePriceFromJson(jsonEncode(stocks));
    print('Average price: ${average.toStringAsFixed(2)}');
  }
}

// ---------------------------------------------------------------
// ADAPTER: implements the interface our code expects, WRAPS the service.
// It converts the data AND translates the call.
// ---------------------------------------------------------------
class XmlToJsonAdapter implements XmlAnalytics {
  final JsonAnalyticsLibrary _library; // the wrapped service (composition)
  XmlToJsonAdapter(this._library);

  @override
  double averagePrice(String xml) {
    final json = _xmlToJson(xml); // 1. convert the data
    return _library.averagePriceFromJson(json); // 2. translate the call
  }

  // Naive parser for this demo. In a real app use package:xml.
  String _xmlToJson(String xml) {
    final pattern = RegExp(
      r'<stock><symbol>(.*?)</symbol><price>(.*?)</price></stock>',
    );
    final stocks = pattern
        .allMatches(xml)
        .map((m) => {'symbol': m.group(1), 'price': double.parse(m.group(2)!)})
        .toList();
    return jsonEncode(stocks);
  }
}

// ---------------------------------------------------------------
// A SECOND service with a totally different API, plus its own adapter.
// The dashboard does not change at all (Open/Closed).
// ---------------------------------------------------------------
class LegacyStatsEngine {
  double computeAvg(List<double> values) =>
      values.reduce((a, b) => a + b) / values.length;
}

class LegacyEngineAdapter implements XmlAnalytics {
  final LegacyStatsEngine _engine;
  LegacyEngineAdapter(this._engine);

  @override
  double averagePrice(String xml) {
    final prices = RegExp(r'<price>(.*?)</price>')
        .allMatches(xml)
        .map((m) => double.parse(m.group(1)!))
        .toList();
    return _engine.computeAvg(prices);
  }
}

void main() {
  const xml =
      '<stocks>'
      '<stock><symbol>AAPL</symbol><price>190.5</price></stock>'
      '<stock><symbol>GOOG</symbol><price>140.0</price></stock>'
      '</stocks>';

  print('--- BAD: conversion inside the dashboard ---');
  BadDashboard().showAverage(xml); // 165.25

  print('\n--- ADAPTER: dashboard talks only to XmlAnalytics ---');
  StockDashboard(XmlToJsonAdapter(JsonAnalyticsLibrary())).showAverage(xml);

  print('\n--- Swap the library: dashboard code unchanged ---');
  StockDashboard(LegacyEngineAdapter(LegacyStatsEngine())).showAverage(xml);
}
