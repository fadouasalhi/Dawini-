// test/widget_test.dart
// Basic smoke test – just checks that DawiniApp renders without crashing.

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dawini/app.dart';
import 'package:dawini/cubits/profiles/profiles_cubit.dart';
import 'package:dawini/cubits/settings/settings_cubit.dart';
import 'package:dawini/providers/app_state.dart';
import 'package:dawini/repositories/profile_repository.dart';
import 'package:dawini/repositories/settings_repository.dart';

void main() {
  testWidgets('DawiniApp smoke test', (WidgetTester tester) async {
    final settingsCubit = SettingsCubit(SettingsRepository());
    final profilesCubit = ProfilesCubit(ProfileRepository());
    await settingsCubit.load();
    await profilesCubit.load();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: settingsCubit),
          BlocProvider.value(value: profilesCubit),
        ],
        child: ChangeNotifierProvider(
          create: (_) => AppState(profilesCubit.state.activeProfile),
          child: const DawiniApp(),
        ),
      ),
    );
    // If the widget tree builds without throwing, the test passes.
    expect(find.byType(DawiniApp), findsOneWidget);
  });
}
