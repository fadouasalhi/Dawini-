// test/widget_test.dart
// Basic smoke test – just checks that DawiniApp renders without crashing.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dawini/providers/app_cubit.dart';
import 'package:dawini/app.dart';

void main() {
  test('app state changes are emitted by the Cubit', () async {
    final cubit = AppCubit();
    final initialState = cubit.state;
    final nextState = cubit.stream.first;

    cubit.setLocale(const Locale('ar'));

    expect(await nextState, isNot(same(initialState)));
    expect(cubit.state.locale, const Locale('ar'));
    await cubit.close();
  });

  testWidgets('DawiniApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AppCubit(),
        child: const DawiniApp(),
      ),
    );
    // If the widget tree builds without throwing, the test passes.
    expect(find.byType(DawiniApp), findsOneWidget);
  });
}
