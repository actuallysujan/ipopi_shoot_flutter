import 'package:flutter/animation.dart';
import 'package:get/get.dart';

import '../../views/auth/login_screen.dart';
import '../../views/auth/splash_screen.dart';
import '../../views/shell/main_shell_screen.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const Duration _transitionDuration = Duration(milliseconds: 220);

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      transition: Transition.fadeIn,
      transitionDuration: _transitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      transition: Transition.fadeIn,
      transitionDuration: _transitionDuration,
      curve: Curves.easeOutCubic,
    ),
    GetPage(
      name: AppRoutes.shell,
      page: () => const MainShellScreen(),
      transition: Transition.fadeIn,
      transitionDuration: _transitionDuration,
      curve: Curves.easeOutCubic,
    ),
  ];
}
