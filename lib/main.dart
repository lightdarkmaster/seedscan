import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:seedscan2/pages/authenticate.dart';
import 'package:seedscan2/pages/homePage.dart';
import 'package:seedscan2/settings/app_settings.dart';
import 'package:seedscan2/theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load persisted preferences before the first frame so the correct theme and
  // lock screen are shown without a visible flash.
  final settings = AppSettings();
  await settings.load();

  runApp(
    ChangeNotifierProvider<AppSettings>.value(
      value: settings,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    return MaterialApp(
      title: 'SeedScan',
      debugShowCheckedModeBanner: false,
      theme: lightMode,
      darkTheme: darkMode,
      themeMode: settings.themeMode,
      // When the app lock is disabled, go straight to the workspace.
      home: settings.appLockEnabled
          ? const AuthenticateBiometric()
          : const Homepage(),
    );
  }
}
