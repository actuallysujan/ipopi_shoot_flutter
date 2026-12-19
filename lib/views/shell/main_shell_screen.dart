import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/routes/app_routes.dart';
import '../../core/text_themes/app_text_themes.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/service_locator.dart';
import '../../data/bloc/auth/auth_bloc.dart';
import '../../data/bloc/auth/auth_state.dart';
import '../../data/bloc/calendar/calendar_bloc.dart';
import '../../data/bloc/calendar/calendar_event.dart';
import '../../data/bloc/calendar/calendar_state.dart';
import '../../data/bloc/expense/expense_bloc.dart';
import '../../data/bloc/expense/expense_event.dart';
import '../../data/bloc/expense/expense_state.dart';
import '../../data/bloc/notification/notification_bloc.dart';
import '../../data/bloc/notification/notification_event.dart';
import '../../data/bloc/notification/notification_state.dart';
import '../../data/bloc/user/user_bloc.dart';
import '../../data/bloc/user/user_event.dart';
import '../../data/bloc/user/user_state.dart';
import '../../data/services/push_notification_service.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/app_loader.dart';
import '../widgets/custom_app_bar.dart';
import 'tabs/expenses_tab.dart';
import 'tabs/home_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/shoots_tab.dart';
import 'tabs/team_tab.dart';
import 'widgets/notifications_sheet.dart';

/// Persistent Shell Screen hosting the Bottom Navigation Bar and lazy-mounted
/// tab views wrapped in [RepaintBoundary] for 120fps navigation smoothness.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  static const List<AppBottomNavItem> _navItems = [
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
  ];

  static const List<String> _tabTitles = [
    AppConstants.appName,
    'Shoot Schedule',
    'Expenses & Approvals',
    'Team Directory',
    'My Profile',
  ];

  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);
  final Set<int> _visitedTabs = <int>{0};
  StreamSubscription<RemoteMessage>? _fcmForegroundSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialRoleData();
    });

    if (sl.isRegistered<PushNotificationService>()) {
      _fcmForegroundSub =
          sl<PushNotificationService>().onForegroundMessage.listen((msg) {
        if (!mounted) return;
        context
            .read<NotificationBloc>()
            .add(const NotificationsFetchRequested(silent: true));

        final pushType = msg.data['type']?.toString() ?? '';
        if (pushType.startsWith('expense_')) {
          final eState = context.read<ExpenseBloc>().state;
          context.read<ExpenseBloc>().add(
                ExpensesFetchRequested(
                  status: eState.selectedStatusFilter,
                  category: eState.selectedCategoryFilter,
                  silent: true,
                ),
              );
        } else if (pushType.startsWith('event_') ||
            pushType == 'site_checkin') {
          final cState = context.read<CalendarBloc>().state;
          context.read<CalendarBloc>().add(
                CalendarEventsFetchRequested(
                  status: cState.selectedStatusFilter,
                  eventType: cState.selectedTypeFilter,
                  silent: true,
                ),
              );
        }

        final title = msg.notification?.title ?? 'New Notification';
        final body = msg.notification?.body ?? '';
        if (body.isNotEmpty) {
          AppSnackbar.info(body, title: title);
        }
      });
    }
  }

  @override
  void dispose() {
    _fcmForegroundSub?.cancel();
    _currentIndex.dispose();
    super.dispose();
  }

  void _loadInitialRoleData() {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    if (AppRoles.canViewTeamDirectory(user.role)) {
      context.read<UserBloc>().add(const UsersFetchRequested());
    }

    // Warm up shoots, expenses & pending approvals, and notifications
    context
        .read<CalendarBloc>()
        .add(const CalendarEventsFetchRequested(silent: true));
    context
        .read<ExpenseBloc>()
        .add(const ExpensesFetchRequested(silent: true));
    context
        .read<NotificationBloc>()
        .add(const NotificationsFetchRequested(silent: true));
  }

  void _selectTab(int index) {
    if (!_visitedTabs.contains(index)) {
      setState(() {
        _visitedTabs.add(index);
      });
    }
    _currentIndex.value = index;
  }

  void _openExpensesWithFilter(String? status) {
    final eState = context.read<ExpenseBloc>().state;
    context.read<ExpenseBloc>().add(
          ExpensesFetchRequested(
            status: status,
            category: eState.selectedCategoryFilter,
          ),
        );
    _selectTab(2);
  }

  Widget _buildTab(int index) {
    if (!_visitedTabs.contains(index)) {
      return AppSizes.shrink;
    }

    final Widget tab = switch (index) {
      0 => HomeTab(
          onNavigateTab: _selectTab,
          onOpenExpensesWithStatus: _openExpensesWithFilter,
        ),
      1 => const ShootsTab(),
      2 => const ExpensesTab(),
      3 => const TeamTab(),
      _ => const ProfileTab(),
    };

    return RepaintBoundary(child: tab);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
              prev.status != curr.status ||
              prev.errorMessage != curr.errorMessage ||
              prev.infoMessage != curr.infoMessage,
          listener: (context, state) {
            if (state.status == AuthStatus.unauthenticated) {
              Get.offAllNamed(AppRoutes.login);
            } else if (state.errorMessage != null) {
              AppSnackbar.error(state.errorMessage!);
            } else if (state.infoMessage != null) {
              AppSnackbar.info(state.infoMessage!);
            }
          },
        ),
        BlocListener<UserBloc, UserState>(
          listenWhen: (prev, curr) =>
              !prev.isSubmitting &&
              (prev.errorMessage != curr.errorMessage ||
                  prev.successMessage != curr.successMessage),
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnackbar.error(state.errorMessage!);
            } else if (state.successMessage != null) {
              AppSnackbar.success(state.successMessage!);
            }
          },
        ),
        BlocListener<CalendarBloc, CalendarState>(
          listenWhen: (prev, curr) =>
              !prev.isSubmitting &&
              (prev.errorMessage != curr.errorMessage ||
                  prev.successMessage != curr.successMessage),
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnackbar.error(state.errorMessage!);
            } else if (state.successMessage != null) {
              AppSnackbar.success(state.successMessage!);
            }
          },
        ),
        BlocListener<ExpenseBloc, ExpenseState>(
          listenWhen: (prev, curr) =>
              !prev.isSubmitting &&
              (prev.errorMessage != curr.errorMessage ||
                  prev.successMessage != curr.successMessage),
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnackbar.error(state.errorMessage!);
            } else if (state.successMessage != null) {
              AppSnackbar.success(state.successMessage!);
            }
          },
        ),
        BlocListener<NotificationBloc, NotificationState>(
          listenWhen: (prev, curr) =>
              prev.errorMessage != curr.errorMessage ||
              prev.successMessage != curr.successMessage,
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnackbar.error(state.errorMessage!);
            } else if (state.successMessage != null) {
              AppSnackbar.success(state.successMessage!);
            }
          },
        ),
      ],
      child: BlocSelector<AuthBloc, AuthState, bool>(
        selector: (s) => s.user != null,
        builder: (context, hasUser) {
          if (!hasUser) {
            return const AppScaffold(
              showAppBar: false,
              body: Center(child: AppLoader(size: 28)),
            );
          }

          return ValueListenableBuilder<int>(
            valueListenable: _currentIndex,
            builder: (context, activeIndex, _) {
              return AppScaffold(
                showAppBar: true,
                title: _tabTitles[activeIndex],
                showBrandIcon: true,
                actions: [
                  BlocSelector<NotificationBloc, NotificationState, int>(
                    selector: (s) => s.unreadCount,
                    builder: (context, unreadCount) {
                      return IconButton(
                        tooltip: 'Notifications',
                        onPressed: () => NotificationsSheet.show(context),
                        icon: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(Icons.notifications_none_rounded),
                            if (unreadCount > 0)
                              Positioned(
                                right: -4,
                                top: -4,
                                child: Container(
                                  padding: AppPadding.symmetric(
                                    horizontal: AppSizes.size4,
                                    vertical: 1,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: AppColors.error,
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    unreadCount > 9 ? '9+' : '$unreadCount',
                                    style: AppTextThemes.white12Regular
                                        .copyWith(fontSize: 10),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                  AppSizes.widthSpace8,
                ],
                body: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: IndexedStack(
                      index: activeIndex,
                      children: [
                        _buildTab(0),
                        _buildTab(1),
                        _buildTab(2),
                        _buildTab(3),
                        _buildTab(4),
                      ],
                    ),
                  ),
                ),
                bottomNavigationBar: AppBottomNavBar(
                  currentIndex: activeIndex,
                  items: _navItems,
                  onTap: _selectTab,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
