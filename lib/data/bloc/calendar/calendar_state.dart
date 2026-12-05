import 'package:equatable/equatable.dart';

import '../../models/calendar_event_model.dart';

class CalendarState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final String? processingEventId;
  final List<CalendarEventModel> events;
  final Map<String, List<CalendarEventModel>> timeline;
  final CalendarEventModel? selectedEvent;
  final String? selectedStatusFilter;
  final String? selectedTypeFilter;
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;

  const CalendarState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.processingEventId,
    this.events = const [],
    this.timeline = const {},
    this.selectedEvent,
    this.selectedStatusFilter,
    this.selectedTypeFilter,
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
  });

  CalendarState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? processingEventId,
    bool clearProcessingEvent = false,
    List<CalendarEventModel>? events,
    Map<String, List<CalendarEventModel>>? timeline,
    CalendarEventModel? selectedEvent,
    bool clearSelectedEvent = false,
    String? selectedStatusFilter,
    bool clearStatusFilter = false,
    String? selectedTypeFilter,
    bool clearTypeFilter = false,
    String? searchQuery,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return CalendarState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      processingEventId: clearProcessingEvent
          ? null
          : (processingEventId ?? this.processingEventId),
      events: events ?? this.events,
      timeline: timeline ?? this.timeline,
      selectedEvent:
          clearSelectedEvent ? null : (selectedEvent ?? this.selectedEvent),
      selectedStatusFilter: clearStatusFilter
          ? null
          : (selectedStatusFilter ?? this.selectedStatusFilter),
      selectedTypeFilter: clearTypeFilter
          ? null
          : (selectedTypeFilter ?? this.selectedTypeFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        processingEventId,
        events,
        timeline,
        selectedEvent,
        selectedStatusFilter,
        selectedTypeFilter,
        searchQuery,
        errorMessage,
        successMessage,
      ];
}
