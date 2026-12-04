import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/routes/app_routes.dart';
import '../../core/text_themes/app_fonts.dart';
import '../../core/text_themes/app_text_field.dart';
import '../../core/text_themes/app_text_themes.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/service_locator.dart';
import '../../core/utils/validators.dart';
import '../../data/bloc/auth/auth_bloc.dart';
import '../../data/bloc/auth/auth_event.dart';
import '../../data/bloc/auth/auth_state.dart';
import '../widgets/app_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _rememberMe = false;

  FlutterSecureStorage get _secureStorage =>
      sl.isRegistered<FlutterSecureStorage>()
          ? sl<FlutterSecureStorage>()
          : const FlutterSecureStorage();

  Future<SharedPreferences> _getPrefs() async {
    if (sl.isRegistered<SharedPreferences>()) {
      return sl<SharedPreferences>();
    }
    return SharedPreferences.getInstance();
  }

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Loads and auto-fills credentials ONLY when `remember_me_status` is true.
  Future<void> _loadSavedCredentials() async {
    final prefs = await _getPrefs();
    final rememberMe = prefs.getBool(AppConstants.rememberMeStatusKey) ?? false;

    if (!rememberMe) {
      return;
    }

    final savedEmail =
        prefs.getString(AppConstants.rememberedUsernameKey) ?? '';
    String savedPassword = '';
    try {
      savedPassword =
          await _secureStorage.read(key: AppConstants.rememberedPasswordKey) ??
              '';
    } catch (_) {
      savedPassword = '';
    }

    if (mounted) {
      setState(() {
        _rememberMe = true;
        _emailController.text = savedEmail;
        _passwordController.text = savedPassword;
      });
    }
  }

  /// Saves credentials when [_rememberMe] is checked, or clears them when unchecked.
  Future<void> _saveOrClearCredentials() async {
    final prefs = await _getPrefs();

    if (_rememberMe) {
      await prefs.setBool(AppConstants.rememberMeStatusKey, true);
      await prefs.setString(
        AppConstants.rememberedUsernameKey,
        _emailController.text.trim(),
      );
      await _secureStorage.write(
        key: AppConstants.rememberedPasswordKey,
        value: _passwordController.text,
      );
    } else {
      await _clearSavedCredentials(prefs);
    }
  }

  Future<void> _clearSavedCredentials([SharedPreferences? existingPrefs]) async {
    final prefs = existingPrefs ?? await _getPrefs();
    await prefs.remove(AppConstants.rememberMeStatusKey);
    await prefs.remove(AppConstants.rememberedUsernameKey);
    try {
      await _secureStorage.delete(key: AppConstants.rememberedPasswordKey);
    } catch (_) {}
  }

  void _toggleRememberMe(bool value) {
    setState(() {
      _rememberMe = value;
    });
    if (!value) {
      _clearSavedCredentials();
    }
  }

  void _submitLogin() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    context.read<AuthBloc>().add(
          AuthLoginSubmitted(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  void _fillDemoCredentials({required String email, required String password}) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = password;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) async {
        if (state.status == AuthStatus.authenticated && state.user != null) {
          await _saveOrClearCredentials();
          AppSnackbar.success(
            'Welcome back, ${state.user!.name} (${AppRoles.label(state.user!.role)})',
            title: 'Signed In',
          );
          Get.offAllNamed(AppRoutes.shell);
        } else if (state.status == AuthStatus.failure &&
            state.errorMessage != null) {
          AppSnackbar.error(state.errorMessage!, title: 'Login Failed');
        } else if (state.infoMessage != null &&
            state.status != AuthStatus.authenticated) {
          AppSnackbar.info(state.infoMessage!, title: 'API Status');
        }
      },
      builder: (context, state) {
        final isSubmitting = state.status == AuthStatus.authenticating;

        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: AppPadding.symmetric(
                  horizontal: AppSizes.size24,
                  vertical: AppSizes.size20,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Centered Title & Subtitle
                        Text(
                          'Log in',
                          textAlign: TextAlign.center,
                          style: AppTextThemes.displayLarge.copyWith(
                            fontSize: AppSizes.size30,
                          ),
                        ),
                        AppSizes.heightSpace10,
                        Padding(
                          padding: AppPadding.symmetric(
                            horizontal: AppSizes.size16,
                          ),
                          child: Text(
                            'Sign in to manage your shoots and schedule.',
                            textAlign: TextAlign.center,
                            style: AppTextThemes.bodyMedium.copyWith(
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                        AppSizes.heightSpace32,

                        // Reusable Pill Email Field
                        AppTextField(
                          controller: _emailController,
                          hintText: 'Email address',
                          fieldType: AppFieldType.email,
                          borderRadius: AppSizes.borderRadiusPill,
                          borderColor: AppColors.surfaceSubtle,
                          enableShadow: true,
                          contentPadding: AppPadding.symmetric(
                            horizontal: AppSizes.size20,
                            vertical: AppSizes.size18,
                          ),
                          prefixIcon: const Icon(
                            Icons.email_rounded,
                            color: AppColors.textSecondary,
                            size: AppSizes.size20,
                          ),
                          textInputAction: TextInputAction.next,
                          enabled: !isSubmitting,
                        ),
                        AppSizes.heightSpace16,

                        // Reusable Pill Password Field
                        AppTextField(
                          controller: _passwordController,
                          hintText: 'Password',
                          fieldType: AppFieldType.password,
                          borderRadius: AppSizes.borderRadiusPill,
                          borderColor: AppColors.surfaceSubtle,
                          enableShadow: true,
                          contentPadding: AppPadding.symmetric(
                            horizontal: AppSizes.size20,
                            vertical: AppSizes.size18,
                          ),
                          prefixIcon: const Icon(
                            Icons.lock_rounded,
                            color: AppColors.textSecondary,
                            size: AppSizes.size20,
                          ),
                          textInputAction: TextInputAction.done,
                          enabled: !isSubmitting,
                          validator: AppValidators.loginPassword,
                          onFieldSubmitted: (_) => _submitLogin(),
                        ),
                        AppSizes.heightSpace14,

                        // Remember Me Row
                        GestureDetector(
                          onTap: isSubmitting
                              ? null
                              : () => _toggleRememberMe(!_rememberMe),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: AppSizes.size20,
                                height: AppSizes.size20,
                                child: Checkbox(
                                  value: _rememberMe,
                                  activeColor: AppColors.primaryYellow,
                                  checkColor: AppColors.textPrimary,
                                  side: const BorderSide(
                                    color: AppColors.checkboxBorder,
                                    width: AppSizes.borderWidthFocused,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.size4,
                                    ),
                                  ),
                                  onChanged: isSubmitting
                                      ? null
                                      : (val) =>
                                          _toggleRememberMe(val ?? false),
                                ),
                              ),
                              AppSizes.widthSpace8,
                              const Text(
                                'Remember me',
                                style: AppTextThemes.labelMedium,
                              ),
                            ],
                          ),
                        ),
                        AppSizes.heightSpace28,

                        // Reusable Primary Yellow Pill Login Button
                        AppButton(
                          label: 'Login',
                          height: AppSizes.buttonHeightLg,
                          borderRadius: AppSizes.borderRadiusPill,
                          isLoading: isSubmitting,
                          textStyle: AppTextThemes.labelLarge.copyWith(
                            fontSize: AppSizes.size16,
                          ),
                          onPressed: _submitLogin,
                        ),
                        AppSizes.heightSpace20,

                        // Contact Admin Prompt Row
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: AppTextThemes.bodyMedium.copyWith(
                                fontSize: 13,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                AppSnackbar.info(
                                  'Account creation is managed by your workspace admin.',
                                  title: 'Access Request',
                                );
                              },
                              child: Text(
                                'Contact Admin!',
                                style: AppTextThemes.labelMedium.copyWith(
                                  fontWeight: AppFonts.bold,
                                  color: AppColors.primaryYellowText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        AppSizes.heightSpace28,

                        const Divider(),
                        AppSizes.heightSpace20,

                        // Quick Role Fill Section
                        Text(
                          'Or Quick Fill Demo Role',
                          textAlign: TextAlign.center,
                          style: AppTextThemes.labelMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        AppSizes.heightSpace18,

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _RoleCircleButton(
                              icon: Icons.shield_outlined,
                              tooltip: 'Super Admin',
                              color: AppColors.superAdminBadge,
                              onTap: isSubmitting
                                  ? null
                                  : () => _fillDemoCredentials(
                                        email: 'admin@ipopi.com',
                                        password: 'Admin@123456',
                                      ),
                            ),
                            AppSizes.widthSpace18,
                            _RoleCircleButton(
                              icon: Icons.groups_2_outlined,
                              tooltip: 'Team Leader',
                              color: AppColors.teamLeaderBadge,
                              onTap: isSubmitting
                                  ? null
                                  : () => _fillDemoCredentials(
                                        email: 'leader1@ipopi.com',
                                        password: 'Leader@123456',
                                      ),
                            ),
                            AppSizes.widthSpace18,
                            _RoleCircleButton(
                              icon: Icons.camera_alt_outlined,
                              tooltip: 'Team Member',
                              color: AppColors.teamMemberBadge,
                              onTap: isSubmitting
                                  ? null
                                  : () => _fillDemoCredentials(
                                        email: 'member1@ipopi.com',
                                        password: 'Member@123456',
                                      ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RoleCircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback? onTap;

  const _RoleCircleButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.surfaceSubtle),
            boxShadow: [
              BoxShadow(
                color: AppColors.black.withValues(alpha: 0.05),
                blurRadius: AppSizes.size12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: color, size: 22),
        ),
      ),
    );
  }
}
