// Root MaterialApp with theme, English/Arabic localization, and text scaling.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'cubits/doctors/doctors_cubit.dart';
import 'cubits/doctors/doctors_state.dart';
import 'cubits/settings/settings_cubit.dart';
import 'cubits/settings/settings_state.dart';
import 'l10n/strings.dart';
import 'theme/app_theme.dart';
import 'screens/language_screen.dart';

// Lets the error listener below show a SnackBar on whatever screen is open.
final _messengerKey = GlobalKey<ScaffoldMessengerState>();

// Lets a tapped reminder open the reminder screen from outside the widgets.
final appNavigatorKey = GlobalKey<NavigatorState>();

class DawiniApp extends StatelessWidget {
  const DawiniApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild the whole app when the language or text size changes.
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settings) {
        return MaterialApp(
          title: 'Dawini',
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: _messengerKey,
          navigatorKey: appNavigatorKey,

          theme: AppTheme.light,

          locale: settings.locale,
          supportedLocales: const [
            Locale('en'), // English – LTR
            Locale('ar'), // Arabic  – RTL
          ],
          // localizationsDelegates provides built-in Material, Widgets (RTL),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          // GlobalWidgetsLocalizations handles RTL/LTR directionality automatically
          // from `locale`. Here we apply the user's chosen textScaler to all routes.
          builder: (innerContext, child) {
            final mq = MediaQuery.of(innerContext);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(settings.textSize.scaleFactor),
              ),
              // Backend problems (offline, message not sent) as a friendly
              // SnackBar, wherever the user is.
              child: BlocListener<DoctorsCubit, DoctorsState>(
                listenWhen: (prev, curr) => prev.errorCount != curr.errorCount,
                listener: (context, state) {
                  final key = state.errorKey;
                  if (key == null) return;
                  _messengerKey.currentState
                    ?..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(context.tr(key))));
                },
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: const LanguageScreen(),
        );
      },
    );
  }
}
