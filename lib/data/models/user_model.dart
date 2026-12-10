import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';

class TeamLeaderSummary extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String designation;

  const TeamLeaderSummary({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.designation = AppDesignations.manager,
  });

  factory TeamLeaderSummary.fromJson(Map<String, dynamic> json) {
    return TeamLeaderSummary(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      role: (json['role'] ?? AppRoles.teamLeader).toString(),
      designation:
          (json['designation'] ?? AppDesignations.manager).toString(),
    );
  }

  @override
  List<Object?> get props => [id, name, email, phone, role, designation];
}

class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String designation;
  final bool isActive;
  final String? teamLeaderId;
  final TeamLeaderSummary? teamLeader;
  final DateTime? lastLoginAt;
  final DateTime? createdAt;
  final DateTime? deactivatedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.designation = AppDesignations.other,
    required this.isActive,
    this.teamLeaderId,
    this.teamLeader,
    this.lastLoginAt,
    this.createdAt,
    this.deactivatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    String? leaderId;
    TeamLeaderSummary? leaderSummary;

    final rawLeader = json['teamLeader'];
    if (rawLeader is Map) {
      leaderSummary = TeamLeaderSummary.fromJson(
        Map<String, dynamic>.from(rawLeader),
      );
      leaderId = leaderSummary.id;
    } else if (rawLeader is String && rawLeader.isNotEmpty) {
      leaderId = rawLeader;
    }

    return UserModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      role: (json['role'] ?? AppRoles.teamMember).toString(),
      designation: (json['designation'] ?? AppDesignations.other).toString(),
      isActive: json['isActive'] ?? true,
      teamLeaderId: leaderId,
      teamLeader: leaderSummary,
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.tryParse(json['lastLoginAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      deactivatedAt: json['deactivatedAt'] != null
          ? DateTime.tryParse(json['deactivatedAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        role,
        designation,
        isActive,
        teamLeaderId,
        teamLeader,
        lastLoginAt,
        createdAt,
        deactivatedAt,
      ];
}
