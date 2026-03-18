import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/inspiration_provider.dart';
import 'services/notification_service.dart';
import 'pages/welcome_page.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  final prefs = await SharedPreferences.getInstance();
  final isFirstLaunch = prefs.getBool('first_launch_done') != true;
  runApp(XiaoTianApp(isFirstLaunch: isFirstLaunch));
}

class XiaoTianApp extends StatelessWidget {
  final bool isFirstLaunch;
  const XiaoTianApp({super.key, required this.isFirstLaunch});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InspirationProvider()..load(),
      child: MaterialApp(
        title: '小田助理',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF10B981),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        home: isFirstLaunch ? const WelcomePage() : const HomePage(),
      ),
    );
  }
}
