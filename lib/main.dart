import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'models/prayer_models.dart';
import 'screens/adhan_alert_screen.dart';
import 'screens/prayer_times_home_screen.dart';
import 'state/app_controller.dart';
import 'theme/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SimpleAdhanApp());
}

class SimpleAdhanApp extends StatefulWidget {
  const SimpleAdhanApp({super.key});

  @override
  State<SimpleAdhanApp> createState() => _SimpleAdhanAppState();
}

class _SimpleAdhanAppState extends State<SimpleAdhanApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AppController(onOpenAlertScreen: _openAlertScreen);
    _controller.initialize();
  }

  void _openAlertScreen(PrayerType prayer) {
    final nav = _navKey.currentState;
    if (nav == null) return;
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => AdhanAlertScreen(
          controller: _controller,
          prayer: prayer,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final isArabic =
            _controller.isInitialized ? _controller.settings.isArabic : true;

        return MaterialApp(
          navigatorKey: _navKey,
          debugShowCheckedModeBanner: false,
          title: isArabic ? 'الأذان البسيط' : 'Simple Adhan',
          locale: Locale(isArabic ? 'ar' : 'en'),
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.background,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.sageAccent,
              surface: AppColors.background,
            ),
          ),
          home: _controller.isInitialized
              ? PrayerTimesHomeScreen(controller: _controller)
              : const Scaffold(
                  backgroundColor: AppColors.background,
                  body: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.sageAccent,
                    ),
                  ),
                ),
        );
      },
    );
  }
}
