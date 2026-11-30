import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('font ada di bundle', (t) async {
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final data = await rootBundle.load('assets/fonts/PlusJakartaSans-$w.ttf');
      expect(data.lengthInBytes, greaterThan(10000));
    }
  });

  testWidgets('logo Catatin ada di bundle', (t) async {
    final svg = await rootBundle.loadString('assets/brand/catatin_logo.svg');
    expect(svg, contains('viewBox="0 0 120 120"'));
  });
}
