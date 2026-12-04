import 'package:equatable/equatable.dart';

sealed class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class UsersFetchRequested extends UserEvent {
  final String? role;
  final bool? isActive;
  final String? teamLeaderId;

  const UsersFetchRequested({
    this.role,
    this.isActive,
    this.teamLeaderId,
  });

  @override
  List<Object?> get props => [role, isActive, teamLeaderId];
}

class TeamLeaderCreateRequested extends UserEvent {
  final String name;
  final String email;
  final String password;
  final String? phone;

  const TeamLeaderCreateRequested({
    required this.name,
    required this.email,
    required this.password,
    this.phone,
  });

  @override
  List<Object?> get props => [name, email, password, phone];
}

class TeamMemberCreateRequested extends UserEvent {
  final String name;
  final String email;
  final String password;
  final String? phone;
  final String? teamLeaderId;

  const TeamMemberCreateRequested({
    required this.name,
    required this.email,
    required this.password,
    this.phone,
    this.teamLeaderId,
  });

  @override
  List<Object?> get props => [name, email, password, phone, teamLeaderId];
}

class UserDeactivateRequested extends UserEvent {
  final String userId;

  const UserDeactivateRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

class UserActivateRequested extends UserEvent {
  final String userId;

  const UserActivateRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

class UserDeleteRequested extends UserEvent {
  final String userId;

  const UserDeleteRequested(this.userId);

  @override
  List<Object?> get props => [userId];
}

class UsersStateCleared extends UserEvent {
  const UsersStateCleared();
}
