import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'services/auth_service.dart';

Future<void> main() async {
    WidgetsFlutterBinding.ensureInitialized();
    final user = await AuthService.currentUser();
    runApp(LagoraApp(user: user));
}

class LagoraApp extends StatelessWidget {
    const LagoraApp({super.key, this.user});

    final Map<String, Object?>? user;

    @override
    Widget build(BuildContext context) {
        return MaterialApp(
            title: 'Lagora',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF14573A)),
                scaffoldBackgroundColor: const Color(0xFFFAF7EC),
                inputDecorationTheme: const InputDecorationTheme(
                    border: OutlineInputBorder(),
                ),
            ),
            home: SplashScreen(user: user),
        );
    }
}
