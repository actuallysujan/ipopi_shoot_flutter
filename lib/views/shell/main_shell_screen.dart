import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/app_snackbar.dart';
import '../../data/bloc/auth/auth_bloc.dart';
import '../../data/bloc/auth/auth_state.dart';
import '../../data/bloc/user/user_bloc.dart';
import '../../data/bloc/user/user_event.dart';
import '../../data/bloc/user/user_state.dart';
import '../widgets/app_bottom_nav_bar.dart';
import '../widgets/app_loader.dart';
import 'tabs/home_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/shoots_tab.dart';
import 'tabs/team_tab.dart';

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
    'Team Directory',
    'My Profile',
  ];

  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);
  final Set<int> _visitedTabs = <int>{0};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialRoleData();
    });
  }

  @override
  void dispose() {
    _currentIndex.dispose();
    super.dispose();
  }

  void _loadInitialRoleData() {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    if (user.role == AppRoles.superAdmin || user.role == AppRoles.teamLeader) {
      context.read<UserBloc>().add(const UsersFetchRequested());
    }
  }

  void _selectTab(int index) {
    if (!_visitedTabs.contains(index)) {
      setState(() {
        _visitedTabs.add(index);
      });
    }
    _currentIndex.value = index;
  }

  Widget _buildTab(int index) {
    if (!_visitedTabs.contains(index)) {
      return AppSizes.shrink;
    }

    final Widget tab = switch (index) {
      0 => HomeTab(onNavigateTab: _selectTab),
      1 => const ShootsTab(),
      2 => const TeamTab(),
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
            return const Scaffold(
              body: Center(child: AppLoader(size: 28)),
            );
          }

          return ValueListenableBuilder<int>(
            valueListenable: _currentIndex,
            builder: (context, activeIndex, _) {
              return Scaffold(
                appBar: AppBar(
                  title: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.primaryYellow,
                          borderRadius: BorderRadius.circular(AppSizes.size10),
                        ),
                        child: const Icon(
                          Icons.camera_enhance_rounded,
                          color: AppColors.textPrimary,
                          size: 19,
                        ),
                      ),
                      AppSizes.widthSpace10,
                      Text(_tabTitles[activeIndex]),
                    ],
                  ),
                ),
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
