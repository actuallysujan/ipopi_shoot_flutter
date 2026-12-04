import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ipopi_shoot_flutter/core/constants/app_colors.dart';
import 'package:ipopi_shoot_flutter/core/network/api_client.dart';
import 'package:ipopi_shoot_flutter/core/text_themes/app_fonts.dart';
import 'package:ipopi_shoot_flutter/core/text_themes/app_text_themes.dart';
import 'package:ipopi_shoot_flutter/data/bloc/auth/auth_bloc.dart';
import 'package:ipopi_shoot_flutter/data/services/api_service.dart';
import 'package:ipopi_shoot_flutter/views/auth/login_screen.dart';
import 'package:ipopi_shoot_flutter/views/widgets/app_button.dart';

void main() {
  testWidgets(
      'LoginScreen uses AppButton, centralized AppColors.white background, and Product Sans',
      (tester) async {
    const storage = FlutterSecureStorage();
    final apiClient = ApiClient(storage: storage);
    final apiService = ApiService(apiClient: apiClient, storage: storage);
    final authBloc = AuthBloc(apiService: apiService);
    addTearDown(authBloc.close);

    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: MaterialApp(
          theme: AppTextThemes.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );

    expect(find.text('Log in'), findsOneWidget);
    expect(find.byType(AppButton), findsOneWidget);

    // Verify Scaffold inherits centralized AppColors.white without manual backgroundColor
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, isNull);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
      AppColors.white,
    );

    // Verify rendered RichText inherits centralized Product Sans fontFamily
    final richText = tester.widget<RichText>(
      find.descendant(
        of: find.text('Log in'),
        matching: find.byType(RichText),
      ),
    );
    expect(richText.text.style?.fontFamily, AppFonts.family);
  });
}
