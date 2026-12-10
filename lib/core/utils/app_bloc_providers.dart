import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/bloc/auth/auth_bloc.dart';
import '../../data/bloc/auth/auth_event.dart';
import '../../data/bloc/calendar/calendar_bloc.dart';
import '../../data/bloc/expense/expense_bloc.dart';
import '../../data/bloc/notification/notification_bloc.dart';
import '../../data/bloc/user/user_bloc.dart';
import 'service_locator.dart';

/// Unified BLoC Provider wrapper registering all application BLoCs via GetIt
class AppBlocProviders extends StatelessWidget {
  final Widget child;

  const AppBlocProviders({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(
          value: sl<AuthBloc>()..add(const AuthSessionCheckRequested()),
        ),
        BlocProvider<UserBloc>.value(
          value: sl<UserBloc>(),
        ),
        BlocProvider<CalendarBloc>.value(
          value: sl<CalendarBloc>(),
        ),
        BlocProvider<ExpenseBloc>.value(
          value: sl<ExpenseBloc>(),
        ),
        BlocProvider<NotificationBloc>.value(
          value: sl<NotificationBloc>(),
        ),
      ],
      child: child,
    );
  }
}
