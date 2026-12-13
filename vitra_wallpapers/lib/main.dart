import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/vitra_theme.dart';
import 'screens/splash_screen.dart';
import 'services/app_state_service.dart';
import 'services/auto_rotate_engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: VitraTheme.bgDark,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final appState = AppStateService();
  await appState.init();
  AutoRotateEngine.instance.attach(appState);

  runApp(VitraApp(appState: appState));
}

class VitraApp extends StatelessWidget {
  final AppStateService appState;

  const VitraApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return VitraStateScope(
      notifier: appState,
      child: MaterialApp(
        title: 'Vitra',
        debugShowCheckedModeBanner: false,
        theme: VitraTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}