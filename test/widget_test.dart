// test/widget_test.dart
// Basic smoke test – just checks that DawiniApp renders without crashing.

import 'package:flutter_test/flutter_test.dart';
import 'package:dawini/app.dart';
import 'package:dawini/main.dart';

void main() {
  testWidgets('DawiniApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(await createApp());
    // If the widget tree builds without throwing, the test passes.
    expect(find.byType(DawiniApp), findsOneWidget);
  });
}
