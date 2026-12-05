import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/constants/app_constants.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'core/text_themes/app_text_themes.dart';
import 'core/utils/app_bloc_providers.dart';
import 'core/utils/service_locator.dart';
import 'data/services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();
  await sl<PushNotificationService>().init();
  runApp(const IpopiShootApp());
}

class IpopiShootApp extends StatelessWidget {
  const IpopiShootApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBlocProviders(
      child: GetMaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTextThemes.lightTheme,
        scrollBehavior: const AppScrollBehavior(),
        defaultTransition: Transition.fadeIn,
        transitionDuration: const Duration(milliseconds: 220),
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
      ),
    );
  }
}
