import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'theme/jarvis_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: J.bg2,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  final prefs = await SharedPreferences.getInstance();
  final adminKey = prefs.getString(kAdminKeyPref)?.trim();
  runApp(EkbAdminApp(initialKey: adminKey));
}

class EkbAdminApp extends StatelessWidget {
  const EkbAdminApp({super.key, this.initialKey});

  final String? initialKey;

  @override
  Widget build(BuildContext context) {
    final hasKey = initialKey != null && initialKey!.isNotEmpty;
    return MaterialApp(
      title: 'EKB · J.A.R.V.I.S.',
      debugShowCheckedModeBanner: false,
      theme: buildJarvisTheme(),
      home: hasKey
          ? HomeShell(adminKey: initialKey!)
          : const LoginScreen(),
    );
  }
}
