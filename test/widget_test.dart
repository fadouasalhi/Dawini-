// test/widget_test.dart
// Basic smoke test – just checks that DawiniApp renders without crashing.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dawini/providers/app_state.dart';
import 'package:dawini/app.dart';

void main() {
  testWidgets('DawiniApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const DawiniApp(),
      ),
    );
    // If the widget tree builds without throwing, the test passes.
    expect(find.byType(DawiniApp), findsOneWidget);
  });
}
