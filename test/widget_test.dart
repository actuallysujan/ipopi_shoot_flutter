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
import 'package:ipopi_shoot_flutter/data/bloc/auth/auth_event.dart';
import 'package:ipopi_shoot_flutter/data/bloc/calendar/calendar_bloc.dart';
import 'package:ipopi_shoot_flutter/data/bloc/calendar/calendar_event.dart';
import 'package:ipopi_shoot_flutter/data/bloc/expense/expense_bloc.dart';
import 'package:ipopi_shoot_flutter/data/bloc/expense/expense_event.dart';
import 'package:ipopi_shoot_flutter/data/bloc/notification/notification_bloc.dart';
import 'package:ipopi_shoot_flutter/data/bloc/user/user_bloc.dart';
import 'package:ipopi_shoot_flutter/data/models/calendar_event_model.dart';
import 'package:ipopi_shoot_flutter/data/models/expense_model.dart';
import 'package:ipopi_shoot_flutter/data/models/health_status_model.dart';
import 'package:ipopi_shoot_flutter/data/models/user_model.dart';
import 'package:ipopi_shoot_flutter/data/services/api_service.dart';
import 'package:ipopi_shoot_flutter/views/auth/login_screen.dart';
import 'package:ipopi_shoot_flutter/views/shell/tabs/home_tab.dart';
import 'package:ipopi_shoot_flutter/views/shell/widgets/create_user_sheet.dart';
import 'package:ipopi_shoot_flutter/views/widgets/app_bottom_nav_bar.dart';
import 'package:ipopi_shoot_flutter/views/widgets/app_button.dart';
import 'package:ipopi_shoot_flutter/views/widgets/app_loader.dart';
import 'package:ipopi_shoot_flutter/views/widgets/custom_app_bar.dart';

class _DelayedFakeApiService extends ApiService {
  final Completer<UserModel> createCompleter = Completer<UserModel>();
  UserModel mockCurrentUser;

  _DelayedFakeApiService({UserModel? currentUser})
      : mockCurrentUser = currentUser ??
            const UserModel(
              id: 'hr_1',
              name: 'Priya HR',
              email: 'hr@ipopi.com',
              role: AppRoles.hr,
              isActive: true,
            ),
        super(
          apiClient: ApiClient(storage: const FlutterSecureStorage()),
          storage: const FlutterSecureStorage(),
        );

  @override
  Future<String?> getToken() async => 'fake_jwt_token';

  @override
  Future<HealthStatusModel> checkHealth() async {
    return const HealthStatusModel(
      success: true,
      status: 'ok',
      database: 'connected',
    );
  }

  @override
  Future<UserModel> getMe() async => mockCurrentUser;

  @override
  Future<UserModel> createTeamMember({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? designation,
    String? teamLeaderId,
  }) {
    return createCompleter.future;
  }

  @override
  Future<List<UserModel>> listUsers({
    String? role,
    String? designation,
    String? presenceStatus,
    bool? isActive,
    String? teamLeaderId,
  }) async {
    return const [
      UserModel(
        id: 'u_1',
        name: 'Aman Verma',
        email: 'aman@ipopi.com',
        role: AppRoles.teamMember,
        designation: AppDesignations.photographerVideographer,
        presenceStatus: PresenceConstants.onSite,
        isActive: true,
      ),
    ];
  }

  @override
  Future<List<UserModel>> trackUserLocations({
    String? role,
    String? designation,
    String? presenceStatus,
    String? shootEventId,
  }) async {
    return listUsers();
  }

  @override
  Future<ExpensesPageResult> listExpenses({
    String? status,
    String? category,
    String? designation,
    String? userId,
    String? shootEventId,
    DateTime? from,
    DateTime? to,
    String? search,
    int page = 1,
    int limit = 30,
  }) async {
    final sample = ExpenseModel(
      id: 'exp_1',
      userId: 'u_1',
      user: const ExpenseUserSummary(
        id: 'u_1',
        name: 'Aman Verma',
        email: 'aman@ipopi.com',
        role: AppRoles.teamMember,
        designation: AppDesignations.photographerVideographer,
      ),
      userDesignation: AppDesignations.photographerVideographer,
      title: 'Studio Cab & Equipment Transport',
      category: ExpenseConstants.catTravel,
      amount: 1850,
      currency: 'INR',
      expenseDate: DateTime(2026, 12, 19, 10, 0),
      status: ExpenseConstants.statusPending,
    );
    return ExpensesPageResult(expenses: [sample], total: 1);
  }

  @override
  Future<ExpenseSummaryModel> getExpenseSummary({
    String? category,
    String? designation,
    String? userId,
    String? shootEventId,
    DateTime? from,
    DateTime? to,
  }) async {
    return const ExpenseSummaryModel(
      totals: ExpenseAggregateStats(
        totalAmount: 5850,
        approvedAmount: 4000,
        pendingAmount: 1850,
        totalCount: 2,
        approvedCount: 1,
        pendingCount: 1,
      ),
    );
  }

  @override
  Future<CalendarEventsResult> listCalendarEvents({
    DateTime? from,
    DateTime? to,
    String? eventType,
    String? status,
    String? priority,
    String? assigneeId,
    String? search,
  }) async {
    final now = DateTime.now();
    final event = CalendarEventModel(
      id: 'evt_1',
      title: 'Bridal Jewelry Campaign Shoot',
      description: 'Main studio floor',
      eventType: CalendarConstants.typeShoot,
      status: CalendarConstants.statusInProgress,
      priority: CalendarConstants.priorityHigh,
      startAt: now,
      endAt: now.add(const Duration(hours: 3)),
      isAllDay: false,
      timezone: 'Asia/Kolkata',
      location: 'Mysore Studio A',
      color: '#4285F4',
      assignees: const [
        EventUserSummary(
          id: 'u_1',
          name: 'Aman Verma',
          email: 'aman@ipopi.com',
          role: AppRoles.teamMember,
          presenceStatus: PresenceConstants.onSite,
        ),
      ],
      reminders: const [],
    );
    return CalendarEventsResult(events: [event], timeline: const {});
  }
}

void main() {
  test('AppRoles RBAC permission matrix matches ipopi-shoot specification', () {
    // 1. Super-Admin: Full system access
    expect(AppRoles.canAddUsers(AppRoles.superAdmin), isTrue);
    expect(AppRoles.canDeactivateOrDeleteUsers(AppRoles.superAdmin), isTrue);
    expect(AppRoles.canScheduleShoots(AppRoles.superAdmin), isTrue);
    expect(AppRoles.canCheckInAtShootSite(AppRoles.superAdmin), isTrue);
    expect(AppRoles.canReviewExpenses(AppRoles.superAdmin), isTrue);
    expect(AppRoles.canSubmitExpenses(AppRoles.superAdmin), isTrue);
    expect(AppRoles.canTrackCrewLocations(AppRoles.superAdmin), isTrue);

    // 2. Team Leader: Add users, schedule shoots, view added users' locations & expenses;
    //    CANNOT approve bills, deactivate users, or delete users
    expect(AppRoles.canAddUsers(AppRoles.teamLeader), isTrue);
    expect(AppRoles.canDeactivateOrDeleteUsers(AppRoles.teamLeader), isFalse);
    expect(AppRoles.canScheduleShoots(AppRoles.teamLeader), isTrue);
    expect(AppRoles.canTrackCrewLocations(AppRoles.teamLeader), isTrue);
    expect(AppRoles.canReviewExpenses(AppRoles.teamLeader), isFalse);

    // 3. HR: Approve expenses, track user locations/status, view team data;
    //    CANNOT schedule shoots or add expenses
    expect(AppRoles.canReviewExpenses(AppRoles.hr), isTrue);
    expect(AppRoles.canTrackCrewLocations(AppRoles.hr), isTrue);
    expect(AppRoles.canViewTeamDirectory(AppRoles.hr), isTrue);
    expect(AppRoles.canScheduleShoots(AppRoles.hr), isFalse);
    expect(AppRoles.canUpdateShootStatus(AppRoles.hr), isFalse);
    expect(AppRoles.canSubmitExpenses(AppRoles.hr), isFalse);
    expect(AppRoles.canAddUsers(AppRoles.hr), isFalse);

    // 4. User (team_member): View shoots, add shoot location & site photo, submit expenses;
    //    CANNOT schedule shoots or approve bills
    expect(AppRoles.canCheckInAtShootSite(AppRoles.teamMember), isTrue);
    expect(AppRoles.canSubmitExpenses(AppRoles.teamMember), isTrue);
    expect(AppRoles.canScheduleShoots(AppRoles.teamMember), isFalse);
    expect(AppRoles.canReviewExpenses(AppRoles.teamMember), isFalse);
    expect(AppRoles.canAddUsers(AppRoles.teamMember), isFalse);
  });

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

  testWidgets('AppBottomNavBar switches 5 tabs smoothly', (tester) async {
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
                    label: 'Expenses',
                    icon: Icons.receipt_long_outlined,
                    activeIcon: Icons.receipt_long_rounded,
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

    await tester.tap(find.text('Expenses'));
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

    expect(find.text('Add Team Member'), findsOneWidget);
    expect(find.text('Creating...'), findsOneWidget);
    expect(find.byType(AppLoader), findsOneWidget);

    fakeService.createCompleter.complete(
      const UserModel(
        id: 'u_1',
        name: 'Aman Verma',
        email: 'aman@ipopi.com',
        role: AppRoles.teamMember,
        isActive: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add Team Member'), findsNothing);
  });

  testWidgets(
      'HR Dashboard hides standalone Location Tracker, Schedule Shoot & Submit Expense while allowing Approve/Reject',
      (tester) async {
    final fakeService = _DelayedFakeApiService();
    final authBloc = AuthBloc(apiService: fakeService)
      ..add(const AuthSessionCheckRequested());
    final userBloc = UserBloc(apiService: fakeService);
    final calendarBloc = CalendarBloc(apiService: fakeService)
      ..add(const CalendarEventsFetchRequested(silent: true));
    final expenseBloc = ExpenseBloc(apiService: fakeService)
      ..add(const ExpensesFetchRequested(silent: true));
    final notifBloc = NotificationBloc(apiService: fakeService);

    addTearDown(authBloc.close);
    addTearDown(userBloc.close);
    addTearDown(calendarBloc.close);
    addTearDown(expenseBloc.close);
    addTearDown(notifBloc.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<UserBloc>.value(value: userBloc),
          BlocProvider<CalendarBloc>.value(value: calendarBloc),
          BlocProvider<ExpenseBloc>.value(value: expenseBloc),
          BlocProvider<NotificationBloc>.value(value: notifBloc),
        ],
        child: MaterialApp(
          theme: AppTextThemes.lightTheme,
          home: AppScaffold(
            title: 'IPOPI Shoot',
            body: HomeTab(onNavigateTab: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Priya HR'), findsOneWidget);
    expect(find.text('Crew Live Location & Status Tracker'), findsNothing);
    expect(find.text('Track Locations'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('View Shoots'),
      150,
    );
    expect(find.text('View Shoots'), findsOneWidget);
    expect(find.text('Schedule Shoot'), findsNothing);
    expect(find.text('Submit Expense'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Studio Cab & Equipment Transport'),
      200,
    );
    expect(find.text('Studio Cab & Equipment Transport'), findsOneWidget);
    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Reject'), findsOneWidget);

    await tester.ensureVisible(find.text('Reject'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();
    expect(find.text('Reject Expense'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Bridal Jewelry Campaign Shoot'),
      250,
    );
    expect(find.text('Bridal Jewelry Campaign Shoot'), findsOneWidget);
    expect(find.text('Awaiting Site Photo'), findsOneWidget);
  });

  testWidgets(
      'Assigned User sees Shoot Location & Photo check-in only when assigned a shoot, without My Status or Presence badges',
      (tester) async {
    final fakeService = _DelayedFakeApiService(
      currentUser: const UserModel(
        id: 'u_1',
        name: 'Aman Verma',
        email: 'aman@ipopi.com',
        role: AppRoles.teamMember,
        designation: AppDesignations.photographerVideographer,
        isActive: true,
      ),
    );
    final authBloc = AuthBloc(apiService: fakeService)
      ..add(const AuthSessionCheckRequested());
    final userBloc = UserBloc(apiService: fakeService);
    final calendarBloc = CalendarBloc(apiService: fakeService)
      ..add(const CalendarEventsFetchRequested(silent: true));
    final expenseBloc = ExpenseBloc(apiService: fakeService)
      ..add(const ExpensesFetchRequested(silent: true));
    final notifBloc = NotificationBloc(apiService: fakeService);

    addTearDown(authBloc.close);
    addTearDown(userBloc.close);
    addTearDown(calendarBloc.close);
    addTearDown(expenseBloc.close);
    addTearDown(notifBloc.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<UserBloc>.value(value: userBloc),
          BlocProvider<CalendarBloc>.value(value: calendarBloc),
          BlocProvider<ExpenseBloc>.value(value: expenseBloc),
          BlocProvider<NotificationBloc>.value(value: notifBloc),
        ],
        child: MaterialApp(
          theme: AppTextThemes.lightTheme,
          home: AppScaffold(
            title: 'IPOPI Shoot',
            body: HomeTab(onNavigateTab: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Aman Verma'), findsOneWidget);
    expect(
      find.text('Assigned Shoot • Confirm Location & Photo'),
      findsOneWidget,
    );
    expect(find.text('My Status'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Site Check-In'),
      150,
    );
    expect(find.text('Site Check-In'), findsOneWidget);
    expect(find.text('Schedule Shoot'), findsNothing);
    expect(find.text('Approve'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Confirm Site Location & Photo'),
      250,
    );
    expect(find.text('Confirm Site Location & Photo'), findsOneWidget);
  });

  testWidgets(
      'User without an assigned shoot sees no location check-in or live status prompts',
      (tester) async {
    final fakeService = _DelayedFakeApiService(
      currentUser: const UserModel(
        id: 'u_unassigned',
        name: 'Rohan Editor',
        email: 'rohan@ipopi.com',
        role: AppRoles.teamMember,
        designation: AppDesignations.editor,
        isActive: true,
      ),
    );
    final authBloc = AuthBloc(apiService: fakeService)
      ..add(const AuthSessionCheckRequested());
    final userBloc = UserBloc(apiService: fakeService);
    final calendarBloc = CalendarBloc(apiService: fakeService)
      ..add(const CalendarEventsFetchRequested(silent: true));
    final expenseBloc = ExpenseBloc(apiService: fakeService)
      ..add(const ExpensesFetchRequested(silent: true));
    final notifBloc = NotificationBloc(apiService: fakeService);

    addTearDown(authBloc.close);
    addTearDown(userBloc.close);
    addTearDown(calendarBloc.close);
    addTearDown(expenseBloc.close);
    addTearDown(notifBloc.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<UserBloc>.value(value: userBloc),
          BlocProvider<CalendarBloc>.value(value: calendarBloc),
          BlocProvider<ExpenseBloc>.value(value: expenseBloc),
          BlocProvider<NotificationBloc>.value(value: notifBloc),
        ],
        child: MaterialApp(
          theme: AppTextThemes.lightTheme,
          home: AppScaffold(
            title: 'IPOPI Shoot',
            body: HomeTab(onNavigateTab: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Rohan Editor'), findsOneWidget);
    expect(
      find.text('Assigned Shoot • Confirm Location & Photo'),
      findsNothing,
    );
    expect(find.text('Site Check-In'), findsNothing);
    expect(find.text('My Status'), findsNothing);
  });
}
