// test/widget_test.dart
// Basic smoke test – just checks that DawiniApp renders without crashing.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dawini/app.dart';
import 'package:dawini/main.dart';
import 'package:dawini/repositories/drug_info_repository.dart';
import 'package:dawini/services/reminder_notifications.dart';

class _NoDrugs implements DrugInfoRepository {
  @override
  Future<List<DrugSuggestion>> search(String query) async => [];
}

void main() {
  testWidgets('DawiniApp smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    // In-memory data, sqflite needs a real device.
    // No phone notifications in a test.
    await tester.pumpWidget(
      await createApp(
        inMemory: true,
        useSupabase: false,
        reminders: NoReminderNotifications(),
        drugInfo: _NoDrugs(),
      ),
    );
    // If the widget tree builds without throwing, the test passes.
    expect(find.byType(DawiniApp), findsOneWidget);
  });
}
