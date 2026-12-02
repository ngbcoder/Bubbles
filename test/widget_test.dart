import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bubbles/main.dart';

void main() {
  testWidgets('BubbleBreakerApp renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: BubbleBreakerApp()));
    expect(find.text('Bubble Breaker'), findsOneWidget);
  });
}
