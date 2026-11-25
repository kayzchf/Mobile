import 'package:flutter/material.dart';
import 'constants/app_theme.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'views/main_navigation.dart';
import 'views/reader_portal/reader_portal_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local notifications & timezone data
  await NotificationService.instance.init();

  // Restore saved session if present; otherwise open in frictionless Guest Mode
  await AuthService.instance.restoreSession();

  runApp(const ArcanovaApp());
}

class ArcanovaApp extends StatelessWidget {
  const ArcanovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    return MaterialApp(
      title: 'ARCANOVA - Tarot & Refleksi Modern',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: user?.isReader == true
          ? const TarotReaderPortalScreen()
          : const MainNavigationScreen(),
    );
  }
}
