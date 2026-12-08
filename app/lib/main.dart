import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pack.dart';
import 'state.dart';
import 'theme.dart';
import 'screens/home.dart';
import 'screens/onboarding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final codes = await Pack.available();
  final code = prefs.getString('pack') ?? codes.first;
  final pack = await Pack.load(codes.contains(code) ? code : codes.first);
  runApp(LanguageApp(state: AppState(prefs, pack)));
}

class LanguageApp extends StatelessWidget {
  final AppState state;
  const LanguageApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: state.pack.nativeName,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(state.palette),
          home: state.onboarded ? const HomeScreen() : const OnboardingScreen(),
        ),
      ),
    );
  }
}
