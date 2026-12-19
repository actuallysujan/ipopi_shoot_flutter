import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';
import 'user_model.dart';

class EventUserSummary extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String? designation;
  final String presenceStatus;
  final UserLocationModel? lastKnownLocation;

  const EventUserSummary({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.designation,
    this.presenceStatus = PresenceConstants.offDuty,
    this.lastKnownLocation,
  });

  factory EventUserSummary.fromDynamic(dynamic raw) {
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      return EventUserSummary(
        id: (map['_id'] ?? map['id'] ?? '').toString(),
        name: (map['name'] ?? '').toString(),
        email: (map['email'] ?? '').toString(),
        phone: map['phone']?.toString(),
        role: (map['role'] ?? AppRoles.teamMember).toString(),
        designation: map['designation']?.toString(),
        presenceStatus:
            (map['presenceStatus'] ?? PresenceConstants.offDuty).toString(),
        lastKnownLocation: map['lastKnownLocation'] is Map
            ? UserLocationModel.fromJson(
                Map<String, dynamic>.from(map['lastKnownLocation'] as Map),
              )
            : null,
      );
    }
    return EventUserSummary(
      id: raw?.toString() ?? '',
      name: '',
      email: '',
      role: AppRoles.teamMember,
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
        presenceStatus,
        lastKnownLocation,
      ];
}

class SitePhotoAttachment extends Equatable {
  final String id;
  final String url;
  final String storagePath;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final DateTime? uploadedAt;

  const SitePhotoAttachment({
    required this.id,
    required this.url,
    required this.storagePath,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    this.uploadedAt,
  });

  factory SitePhotoAttachment.fromJson(Map<String, dynamic> json) {
    return SitePhotoAttachment(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      storagePath: (json['storagePath'] ?? '').toString(),
      fileName: (json['fileName'] ?? 'site_photo.jpg').toString(),
      mimeType: (json['mimeType'] ?? 'image/jpeg').toString(),
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.tryParse(json['uploadedAt'].toString())?.toLocal()
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        url,
        storagePath,
        fileName,
        mimeType,
        sizeBytes,
        uploadedAt,
      ];
}

class SiteCheckInModel extends Equatable {
  final String id;
  final EventUserSummary user;
  final String locationName;
  final double? latitude;
  final double? longitude;
  final String? mapsUrl;
  final String status;
  final String notes;
  final List<SitePhotoAttachment> photos;
  final DateTime? checkedInAt;

  const SiteCheckInModel({
    required this.id,
    required this.user,
    required this.locationName,
    this.latitude,
    this.longitude,
    this.mapsUrl,
    this.status = PresenceConstants.onSite,
    this.notes = '',
    this.photos = const [],
    this.checkedInAt,
  });

  factory SiteCheckInModel.fromJson(Map<String, dynamic> json) {
    final rawPhotos = (json['photos'] as List?) ?? const [];
    return SiteCheckInModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      user: EventUserSummary.fromDynamic(json['user']),
      locationName: (json['locationName'] ?? '').toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      mapsUrl: json['mapsUrl']?.toString(),
      status: (json['status'] ?? PresenceConstants.onSite).toString(),
      notes: (json['notes'] ?? '').toString(),
      photos: rawPhotos
          .whereType<Map>()
          .map((p) => SitePhotoAttachment.fromJson(Map<String, dynamic>.from(p)))
          .toList(),
      checkedInAt: json['checkedInAt'] != null
          ? DateTime.tryParse(json['checkedInAt'].toString())?.toLocal()
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        user,
        locationName,
        latitude,
        longitude,
        mapsUrl,
        status,
        notes,
        photos,
        checkedInAt,
      ];
}

class EventReminderModel extends Equatable {
  final String id;
  final int minutesBefore;
  final DateTime? triggerAt;
  final bool sent;

  const EventReminderModel({
    required this.id,
    required this.minutesBefore,
    this.triggerAt,
    required this.sent,
  });

  factory EventReminderModel.fromJson(Map<String, dynamic> json) {
    return EventReminderModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      minutesBefore: (json['minutesBefore'] as num?)?.toInt() ?? 60,
      triggerAt: json['triggerAt'] != null
          ? DateTime.tryParse(json['triggerAt'].toString())
          : null,
      sent: json['sent'] == true,
    );
  }

  @override
  List<Object?> get props => [id, minutesBefore, triggerAt, sent];
}

class CalendarEventModel extends Equatable {
  final String id;
  final String title;
  final String description;
  final String eventType;
  final String status;
  final String priority;
  final DateTime startAt;
  final DateTime endAt;
  final bool isAllDay;
  final String timezone;
  final String? location;
  final String color;
  final String? clientName;
  final String? clientPhone;
  final EventUserSummary? createdBy;
  final List<EventUserSummary> assignees;
  final List<EventReminderModel> reminders;
  final List<SiteCheckInModel> siteCheckIns;
  final DateTime? createdAt;

  const CalendarEventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.eventType,
    required this.status,
    required this.priority,
    required this.startAt,
    required this.endAt,
    required this.isAllDay,
    required this.timezone,
    this.location,
    required this.color,
    this.clientName,
    this.clientPhone,
    this.createdBy,
    this.assignees = const [],
    this.reminders = const [],
    this.siteCheckIns = const [],
    this.createdAt,
  });

  bool isAssignedTo(String userId) =>
      assignees.any((u) => u.id == userId);

  factory CalendarEventModel.fromJson(Map<String, dynamic> json) {
    final start = DateTime.tryParse(json['startAt']?.toString() ?? '') ??
        DateTime.now();
    final end = DateTime.tryParse(json['endAt']?.toString() ?? '') ??
        start.add(const Duration(hours: 1));

    final rawAssignees = (json['assignees'] as List?) ?? const [];
    final rawReminders = (json['reminders'] as List?) ?? const [];
    final rawCheckIns = (json['siteCheckIns'] as List?) ?? const [];

    return CalendarEventModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      eventType: (json['eventType'] ?? 'shoot').toString(),
      status: (json['status'] ?? 'scheduled').toString(),
      priority: (json['priority'] ?? 'medium').toString(),
      startAt: start.toLocal(),
      endAt: end.toLocal(),
      isAllDay: json['isAllDay'] == true,
      timezone: (json['timezone'] ?? 'Asia/Kolkata').toString(),
      location: json['location']?.toString(),
      color: (json['color'] ?? '#4285F4').toString(),
      clientName: json['clientName']?.toString(),
      clientPhone: json['clientPhone']?.toString(),
      createdBy: json['createdBy'] != null
          ? EventUserSummary.fromDynamic(json['createdBy'])
          : null,
      assignees: rawAssignees
          .map(EventUserSummary.fromDynamic)
          .where((u) => u.id.isNotEmpty)
          .toList(),
      reminders: rawReminders
          .whereType<Map>()
          .map(
            (e) => EventReminderModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      siteCheckIns: rawCheckIns
          .whereType<Map>()
          .map((c) => SiteCheckInModel.fromJson(Map<String, dynamic>.from(c)))
          .toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())?.toLocal()
          : null,
    );
  }

  CalendarEventModel copyWithStatus(String nextStatus) {
    return CalendarEventModel(
      id: id,
      title: title,
      description: description,
      eventType: eventType,
      status: nextStatus,
      priority: priority,
      startAt: startAt,
      endAt: endAt,
      isAllDay: isAllDay,
      timezone: timezone,
      location: location,
      color: color,
      clientName: clientName,
      clientPhone: clientPhone,
      createdBy: createdBy,
      assignees: assignees,
      reminders: reminders,
      siteCheckIns: siteCheckIns,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        eventType,
        status,
        priority,
        startAt,
        endAt,
        isAllDay,
        timezone,
        location,
        color,
        clientName,
        clientPhone,
        createdBy,
        assignees,
        reminders,
        siteCheckIns,
        createdAt,
      ];
}

class CalendarEventsResult extends Equatable {
  final List<CalendarEventModel> events;
  final Map<String, List<CalendarEventModel>> timeline;

  const CalendarEventsResult({
    required this.events,
    required this.timeline,
  });

  @override
  List<Object?> get props => [events, timeline];
}
