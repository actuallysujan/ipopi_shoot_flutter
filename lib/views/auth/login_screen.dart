import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/routes/app_routes.dart';
import '../../core/text_themes/app_fonts.dart';
import '../../core/text_themes/app_text_themes.dart';
import '../../core/utils/app_snackbar.dart';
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

  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated && state.user != null) {
          AppSnackbar.success(
            'Welcome back, ${state.user!.name} (${AppRoles.label(state.user!.role)})',
            title: 'Signed In',
          );
          Get.offAllNamed(AppRoutes.dashboard);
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
                            'Enter your email and password to securely access your account and manage your services.',
                            textAlign: TextAlign.center,
                            style: AppTextThemes.bodyMedium.copyWith(
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                        AppSizes.heightSpace32,

                        // Pill Email Field
                        _PillTextField(
                          controller: _emailController,
                          hintText: 'Email address',
                          prefixIcon: Icons.email_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          enabled: !isSubmitting,
                          validator: AppValidators.email,
                        ),
                        AppSizes.heightSpace16,

                        // Pill Password Field
                        _PillTextField(
                          controller: _passwordController,
                          hintText: 'Password',
                          prefixIcon: Icons.lock_rounded,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          enabled: !isSubmitting,
                          validator: AppValidators.loginPassword,
                          onFieldSubmitted: (_) => _submitLogin(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.textSecondary,
                              size: AppSizes.size20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        AppSizes.heightSpace14,

                        // Remember Me & Forgot Password Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _rememberMe = !_rememberMe;
                                });
                              },
                              child: Row(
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
                                      onChanged: (val) {
                                        setState(() {
                                          _rememberMe = val ?? false;
                                        });
                                      },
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
                            TextButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () {
                                      AppSnackbar.info(
                                        'Contact your Super Admin to reset your password.',
                                        title: 'Forgot Password',
                                      );
                                    },
                              style: TextButton.styleFrom(
                                padding: AppPadding.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Forgot Password',
                                style: AppTextThemes.labelMedium.copyWith(
                                  fontWeight: AppFonts.bold,
                                ),
                              ),
                            ),
                          ],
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

                        // Sign Up Prompt Row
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
                                'Sign Up here',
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

class _PillTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool enabled;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final ValueChanged<String>? onFieldSubmitted;

  const _PillTextField({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.enabled = true,
    this.validator,
    this.suffixIcon,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.borderRadiusPill),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.03),
            blurRadius: AppSizes.size14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        enabled: enabled,
        validator: validator,
        onFieldSubmitted: onFieldSubmitted,
        style: AppTextThemes.titleMedium.copyWith(fontSize: AppSizes.size14),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTextThemes.bodyMedium.copyWith(
            fontSize: AppSizes.size14,
            color: AppColors.textMuted,
          ),
          filled: true,
          fillColor: AppColors.fieldFill,
          contentPadding: AppPadding.symmetric(
            horizontal: AppSizes.size20,
            vertical: AppSizes.size18,
          ),
          prefixIcon: Padding(
            padding: AppPadding.only(
              left: AppSizes.size18,
              right: AppSizes.size12,
            ),
            child: Icon(
              prefixIcon,
              color: AppColors.textSecondary,
              size: AppSizes.size20,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 48),
          suffixIcon: suffixIcon != null
              ? Padding(
                  padding: AppPadding.only(right: AppSizes.size8),
                  child: suffixIcon,
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusPill),
            borderSide: const BorderSide(color: AppColors.surfaceSubtle),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusPill),
            borderSide: const BorderSide(color: AppColors.surfaceSubtle),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusPill),
            borderSide: const BorderSide(
              color: AppColors.primaryYellowBorder,
              width: AppSizes.borderWidthFocused,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusPill),
            borderSide: const BorderSide(color: AppColors.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusPill),
            borderSide: const BorderSide(
              color: AppColors.error,
              width: AppSizes.borderWidthFocused,
            ),
          ),
        ),
      ),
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
