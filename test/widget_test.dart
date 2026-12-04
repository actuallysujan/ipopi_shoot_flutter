import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ipopi_shoot_flutter/core/constants/app_colors.dart';
import 'package:ipopi_shoot_flutter/core/constants/app_constants.dart';
import 'package:ipopi_shoot_flutter/core/network/api_client.dart';
import 'package:ipopi_shoot_flutter/core/text_themes/app_fonts.dart';
import 'package:ipopi_shoot_flutter/core/text_themes/app_text_field.dart';
import 'package:ipopi_shoot_flutter/core/text_themes/app_text_themes.dart';
import 'package:ipopi_shoot_flutter/data/bloc/auth/auth_bloc.dart';
import 'package:ipopi_shoot_flutter/data/bloc/user/user_bloc.dart';
import 'package:ipopi_shoot_flutter/data/models/user_model.dart';
import 'package:ipopi_shoot_flutter/data/services/api_service.dart';
import 'package:ipopi_shoot_flutter/views/auth/login_screen.dart';
import 'package:ipopi_shoot_flutter/views/shell/widgets/create_user_sheet.dart';
import 'package:ipopi_shoot_flutter/views/widgets/app_bottom_nav_bar.dart';
import 'package:ipopi_shoot_flutter/views/widgets/app_button.dart';
import 'package:ipopi_shoot_flutter/views/widgets/app_loader.dart';
import 'package:ipopi_shoot_flutter/views/widgets/custom_app_bar.dart';

class _DelayedFakeApiService extends ApiService {
  final Completer<UserModel> createCompleter = Completer<UserModel>();

  _DelayedFakeApiService()
      : super(
          apiClient: ApiClient(storage: const FlutterSecureStorage()),
          storage: const FlutterSecureStorage(),
        );

  @override
  Future<UserModel> createTeamMember({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? teamLeaderId,
  }) {
    return createCompleter.future;
  }

  @override
  Future<List<UserModel>> listUsers({
    String? role,
    bool? isActive,
    String? teamLeaderId,
  }) async {
    return const [
      UserModel(
        id: '1',
        name: 'Aman Verma',
        email: 'aman@ipopi.com',
        role: AppRoles.teamMember,
        isActive: true,
      ),
    ];
  }
}

void main() {
  testWidgets(
      'LoginScreen disables AppBar (showAppBar: false) and leaves fields blank when remember_me is false',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});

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
    await tester.pumpAndSettle();

    expect(find.text('Log in'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(AppTextField), findsNWidgets(2));
    expect(find.byType(AppButton), findsOneWidget);

    final fields =
        tester.widgetList<AppTextField>(find.byType(AppTextField)).toList();
    expect(fields[0].controller.text, isEmpty);
    expect(fields[1].controller.text, isEmpty);

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, isNull);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
      AppColors.white,
    );

    final richText = tester.widget<RichText>(
      find.descendant(
        of: find.text('Log in'),
        matching: find.byType(RichText),
      ),
    );
    expect(richText.text.style?.fontFamily, AppFonts.family);
  });

  testWidgets(
      'LoginScreen auto-fills email and password when remember_me_status is true',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.rememberMeStatusKey: true,
      AppConstants.rememberedUsernameKey: 'admin@ipopi.com',
    });
    FlutterSecureStorage.setMockInitialValues({
      AppConstants.rememberedPasswordKey: 'Admin@123456',
    });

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
    await tester.pumpAndSettle();

    final fields =
        tester.widgetList<AppTextField>(find.byType(AppTextField)).toList();
    expect(fields[0].controller.text, 'admin@ipopi.com');
    expect(fields[1].controller.text, 'Admin@123456');

    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.value, isTrue);
  });

  testWidgets(
      'AppScaffold toggles primaryYellow CustomAppBar with showAppBar true/false',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTextThemes.lightTheme,
        home: const AppScaffold(
          showAppBar: true,
          title: 'Shoot Schedule',
          body: SizedBox(),
        ),
      ),
    );

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Shoot Schedule'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(AppBar))).appBarTheme.backgroundColor,
      AppColors.primaryYellow,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTextThemes.lightTheme,
        home: const AppScaffold(
          showAppBar: false,
          title: 'Hidden Bar',
          body: SizedBox(),
        ),
      ),
    );

    expect(find.byType(AppBar), findsNothing);
  });

  testWidgets('AppBottomNavBar switches tabs smoothly', (tester) async {
    int selected = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTextThemes.lightTheme,
        home: StatefulBuilder(
          builder: (context, setState) {
            return AppScaffold(
              showAppBar: true,
              title: 'IPOPI Shoot',
              body: const SizedBox(),
              bottomNavigationBar: AppBottomNavBar(
                currentIndex: selected,
                onTap: (idx) => setState(() => selected = idx),
                items: const [
                  AppBottomNavItem(
                    label: 'Home',
                    icon: Icons.grid_view_outlined,
                    activeIcon: Icons.grid_view_rounded,
                  ),
                  AppBottomNavItem(
                    label: 'Shoots',
                    icon: Icons.videocam_outlined,
                    activeIcon: Icons.videocam_rounded,
                  ),
                  AppBottomNavItem(
                    label: 'Team',
                    icon: Icons.groups_2_outlined,
                    activeIcon: Icons.groups_2_rounded,
                  ),
                  AppBottomNavItem(
                    label: 'Profile',
                    icon: Icons.person_outline_rounded,
                    activeIcon: Icons.person_rounded,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Team'));
    await tester.pumpAndSettle();
    expect(selected, 2);
  });

  testWidgets(
      'CreateUserSheet shows Creating... in button while submitting, then closes sheet',
      (tester) async {
    final fakeService = _DelayedFakeApiService();
    final userBloc = UserBloc(apiService: fakeService);
    addTearDown(userBloc.close);

    await tester.pumpWidget(
      BlocProvider<UserBloc>.value(
        value: userBloc,
        child: MaterialApp(
          theme: AppTextThemes.lightTheme,
          home: Builder(
            builder: (context) => AppScaffold(
              title: 'Team',
              body: Center(
                child: AppButton(
                  width: 180,
                  label: 'Open Sheet',
                  onPressed: () => CreateUserSheet.show(
                    context,
                    isCreatingLeader: false,
                    currentUserRole: AppRoles.teamLeader,
                    availableLeaders: const [],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    expect(find.text('Add Team Member'), findsOneWidget);
    expect(find.text('Create Member'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Aman Verma');
    await tester.enterText(fields.at(1), 'aman@ipopi.com');
    await tester.enterText(fields.at(2), 'Member@123');

    await tester.ensureVisible(find.text('Create Member'));
    await tester.tap(find.text('Create Member'));
    await tester.pump();

    // Sheet stays open and displays "Creating..." + spinner in button
    expect(find.text('Add Team Member'), findsOneWidget);
    expect(find.text('Creating...'), findsOneWidget);
    expect(find.byType(AppLoader), findsOneWidget);

    // Resolve the API call -> sheet closes cleanly
    fakeService.createCompleter.complete(
      const UserModel(
        id: '1',
        name: 'Aman Verma',
        email: 'aman@ipopi.com',
        role: AppRoles.teamMember,
        isActive: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add Team Member'), findsNothing);
  });
}
