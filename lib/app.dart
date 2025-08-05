// lib/app.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:goalmate/theme/app_theme.dart';
import 'routes/route_names.dart';
import 'routes/app_routes.dart';

class GoalMateApp extends StatelessWidget {
  const GoalMateApp({super.key});

  @override
  Widget build(BuildContext context) {

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GoalMate',
      themeMode: ThemeMode.system,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      initialRoute: RouteNames.splash,
      getPages: AppRoutes.routes,
    );
  }
}
