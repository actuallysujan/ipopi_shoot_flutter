import 'package:equatable/equatable.dart';

sealed class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class UsersFetchRequested extends UserEvent {
  final String? role;
  final String? designation;
  final bool? isActive;
  final String? teamLeaderId;

  const UsersFetchRequested({
    this.role,
    this.designation,
    this.isActive,
    this.teamLeaderId,
  });

  @override
  List<Object?> get props => [role, designation, isActive, teamLeaderId];
}

class HrUserCreateRequested extends UserEvent {
  final String name;
  final String email;
  final String password;
  final String? phone;
  final String? designation;

  const HrUserCreateRequested({
    required this.name,
    required this.email,
    required this.password,
    this.phone,
    this.designation,
  });

  @override
  List<Object?> get props => [name, email, password, phone, designation];
}

class TeamLeaderCreateRequested extends UserEvent {
  final String name;
  final String email;
  final String password;
  final String? phone;
  final String? designation;

  const TeamLeaderCreateRequested({
    required this.name,
    required this.email,
    required this.password,
    this.phone,
    this.designation,
  });

  @override
  List<Object?> get props => [name, email, password, phone, designation];
}

class TeamMemberCreateRequested extends UserEvent {
  final String name;
  final String email;
  final String password;
  final String? phone;
  final String? designation;
  final String? teamLeaderId;

  const TeamMemberCreateRequested({
    required this.name,
    required this.email,
    required this.password,
    this.phone,
    this.designation,
    this.teamLeaderId,
  });

  @override
  List<Object?> get props => [
        name,
        email,
        password,
        phone,
        designation,
        teamLeaderId,
      ];
}

class UserDesignationUpdateRequested extends UserEvent {
  final String userId;
  final String designation;

  const UserDesignationUpdateRequested({
    required this.userId,
    required this.designation,
  });

  @override
  List<Object?> get props => [userId, designation];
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
