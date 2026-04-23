import 'package:connect_b/app/router/app_router.dart';
import 'package:connect_b/app/theme/app_theme.dart';
import 'package:connect_b/core/services/navigation_service.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ConnectBApp());
}

class ConnectBApp extends StatelessWidget {
  const ConnectBApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BAUST Connect',
      theme: AppTheme.light,
      navigatorKey: NavigationService.instance.navigatorKey,
      initialRoute: AppRoutes.login,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
