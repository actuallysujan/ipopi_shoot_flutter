import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';

class TeamLeaderSummary extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String? designation;

  const TeamLeaderSummary({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.designation,
  });

  factory TeamLeaderSummary.fromJson(Map<String, dynamic> json) {
    return TeamLeaderSummary(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      role: (json['role'] ?? AppRoles.teamLeader).toString(),
      designation: json['designation']?.toString(),
    );
  }

  @override
  List<Object?> get props => [id, name, email, phone, role, designation];
}

class UserLocationModel extends Equatable {
  final String? locationName;
  final double? latitude;
  final double? longitude;
  final String? mapsUrl;
  final String? sitePhotoUrl;
  final String? shootEventId;
  final String? shootEventTitle;
  final DateTime? updatedAt;

  const UserLocationModel({
    this.locationName,
    this.latitude,
    this.longitude,
    this.mapsUrl,
    this.sitePhotoUrl,
    this.shootEventId,
    this.shootEventTitle,
    this.updatedAt,
  });

  bool get hasLocation =>
      (locationName != null && locationName!.trim().isNotEmpty) ||
      (latitude != null && longitude != null);

  factory UserLocationModel.fromJson(Map<String, dynamic> json) {
    String? shootId;
    String? shootTitle;
    final rawShoot = json['shootEvent'];
    if (rawShoot is Map) {
      shootId = (rawShoot['_id'] ?? rawShoot['id'] ?? '').toString();
      shootTitle = rawShoot['title']?.toString();
    } else if (rawShoot is String && rawShoot.isNotEmpty) {
      shootId = rawShoot;
    }

    return UserLocationModel(
      locationName: json['locationName']?.toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      mapsUrl: json['mapsUrl']?.toString(),
      sitePhotoUrl: json['sitePhotoUrl']?.toString(),
      shootEventId: shootId,
      shootEventTitle: shootTitle,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())?.toLocal()
          : null,
    );
  }

  @override
  List<Object?> get props => [
        locationName,
        latitude,
        longitude,
        mapsUrl,
        sitePhotoUrl,
        shootEventId,
        shootEventTitle,
        updatedAt,
      ];
}

class UserModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String? designation;
  final bool isActive;
  final String presenceStatus;
  final UserLocationModel? lastKnownLocation;
  final String? teamLeaderId;
  final TeamLeaderSummary? teamLeader;
  final String? createdById;
  final DateTime? lastLoginAt;
  final DateTime? createdAt;
  final DateTime? deactivatedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.designation,
    required this.isActive,
    this.presenceStatus = PresenceConstants.offDuty,
    this.lastKnownLocation,
    this.teamLeaderId,
    this.teamLeader,
    this.createdById,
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

    String? parsedCreatedBy;
    final rawCreatedBy = json['createdBy'];
    if (rawCreatedBy is Map) {
      parsedCreatedBy =
          (rawCreatedBy['_id'] ?? rawCreatedBy['id'])?.toString();
    } else if (rawCreatedBy is String && rawCreatedBy.isNotEmpty) {
      parsedCreatedBy = rawCreatedBy;
    }

    UserLocationModel? parsedLocation;
    if (json['lastKnownLocation'] is Map) {
      parsedLocation = UserLocationModel.fromJson(
        Map<String, dynamic>.from(json['lastKnownLocation'] as Map),
      );
    }

    return UserModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      role: (json['role'] ?? AppRoles.teamMember).toString(),
      designation: json['designation']?.toString(),
      isActive: json['isActive'] ?? true,
      presenceStatus:
          (json['presenceStatus'] ?? PresenceConstants.offDuty).toString(),
      lastKnownLocation: parsedLocation,
      teamLeaderId: leaderId,
      teamLeader: leaderSummary,
      createdById: parsedCreatedBy,
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.tryParse(json['lastLoginAt'].toString())?.toLocal()
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())?.toLocal()
          : null,
      deactivatedAt: json['deactivatedAt'] != null
          ? DateTime.tryParse(json['deactivatedAt'].toString())?.toLocal()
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
        presenceStatus,
        lastKnownLocation,
        teamLeaderId,
        teamLeader,
        createdById,
        lastLoginAt,
        createdAt,
        deactivatedAt,
      ];
}
