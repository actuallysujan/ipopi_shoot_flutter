import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/routes/app_routes.dart';
import '../../core/text_themes/app_text_themes.dart';
import '../../data/bloc/auth/auth_bloc.dart';
import '../../data/bloc/auth/auth_state.dart';
import '../widgets/app_loader.dart';
import '../widgets/custom_app_bar.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  void _routeForState(AuthState state) {
    if (state.status == AuthStatus.authenticated && state.user != null) {
      Get.offAllNamed(AppRoutes.shell);
    } else if (state.status == AuthStatus.unauthenticated ||
        state.status == AuthStatus.failure) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        _routeForState(context.read<AuthBloc>().state);
      }
    });

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) => _routeForState(state),
      child: AppScaffold(
        showAppBar: false,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primaryYellow,
                  borderRadius: BorderRadius.circular(AppSizes.size20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryYellow.withValues(alpha: 0.35),
                      blurRadius: AppSizes.size20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.camera_enhance_rounded,
                  color: AppColors.textPrimary,
                  size: 36,
                ),
              ),
              AppSizes.heightSpace20,
              const Text(
                AppConstants.appName,
                style: AppTextThemes.primary28Bold,
              ),
              AppSizes.heightSpace6,
              const Text(
                'Connecting to ipopi-shoot workspace...',
                style: AppTextThemes.secondary14Regular,
              ),
              AppSizes.heightSpace28,
              const AppLoader(
                size: 26,
                strokeWidth: 2.6,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
