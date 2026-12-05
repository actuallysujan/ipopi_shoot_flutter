import 'package:equatable/equatable.dart';

import '../../../core/constants/app_constants.dart';

sealed class CalendarEvent extends Equatable {
  const CalendarEvent();

  @override
  List<Object?> get props => [];
}

class CalendarEventsFetchRequested extends CalendarEvent {
  final DateTime? from;
  final DateTime? to;
  final String? eventType;
  final String? status;
  final String? priority;
  final String? assigneeId;
  final String? search;
  final bool silent;

  const CalendarEventsFetchRequested({
    this.from,
    this.to,
    this.eventType,
    this.status,
    this.priority,
    this.assigneeId,
    this.search,
    this.silent = false,
  });

  @override
  List<Object?> get props => [
        from,
        to,
        eventType,
        status,
        priority,
        assigneeId,
        search,
        silent,
      ];
}

class CalendarEventDetailRequested extends CalendarEvent {
  final String eventId;

  const CalendarEventDetailRequested(this.eventId);

  @override
  List<Object?> get props => [eventId];
}

class CalendarEventCreateRequested extends CalendarEvent {
  final String title;
  final String? description;
  final String eventType;
  final String status;
  final String priority;
  final DateTime startAt;
  final DateTime? endAt;
  final bool isAllDay;
  final String? location;
  final String? clientName;
  final String? clientPhone;
  final List<String>? assignees;

  const CalendarEventCreateRequested({
    required this.title,
    this.description,
    this.eventType = CalendarConstants.typeShoot,
    this.status = CalendarConstants.statusScheduled,
    this.priority = CalendarConstants.priorityMedium,
    required this.startAt,
    this.endAt,
    this.isAllDay = false,
    this.location,
    this.clientName,
    this.clientPhone,
    this.assignees,
  });

  @override
  List<Object?> get props => [
        title,
        description,
        eventType,
        status,
        priority,
        startAt,
        endAt,
        isAllDay,
        location,
        clientName,
        clientPhone,
        assignees,
      ];
}

class CalendarEventUpdateRequested extends CalendarEvent {
  final String eventId;
  final Map<String, dynamic> updates;

  const CalendarEventUpdateRequested({
    required this.eventId,
    required this.updates,
  });

  @override
  List<Object?> get props => [eventId, updates];
}

class CalendarEventStatusUpdateRequested extends CalendarEvent {
  final String eventId;
  final String status;

  const CalendarEventStatusUpdateRequested({
    required this.eventId,
    required this.status,
  });

  @override
  List<Object?> get props => [eventId, status];
}

class CalendarEventDeleteRequested extends CalendarEvent {
  final String eventId;

  const CalendarEventDeleteRequested(this.eventId);

  @override
  List<Object?> get props => [eventId];
}

class CalendarStateCleared extends CalendarEvent {
  const CalendarStateCleared();
}
