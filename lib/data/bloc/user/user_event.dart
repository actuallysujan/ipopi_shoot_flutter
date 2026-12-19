import 'package:equatable/equatable.dart';

import '../../models/expense_model.dart';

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

class TrackedLocationsFetchRequested extends UserEvent {
  final String? role;
  final String? designation;
  final String? presenceStatus;
  final String? shootEventId;
  final bool silent;

  const TrackedLocationsFetchRequested({
    this.role,
    this.designation,
    this.presenceStatus,
    this.shootEventId,
    this.silent = false,
  });

  @override
  List<Object?> get props => [
        role,
        designation,
        presenceStatus,
        shootEventId,
        silent,
      ];
}

class MyLocationStatusUpdateRequested extends UserEvent {
  final String? locationName;
  final double? latitude;
  final double? longitude;
  final String? status;
  final String? shootEventId;
  final List<PickedBillFile>? sitePhotos;

  const MyLocationStatusUpdateRequested({
    this.locationName,
    this.latitude,
    this.longitude,
    this.status,
    this.shootEventId,
    this.sitePhotos,
  });

  @override
  List<Object?> get props => [
        locationName,
        latitude,
        longitude,
        status,
        shootEventId,
        sitePhotos,
      ];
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
