import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/api_service.dart';
import 'calendar_event.dart';
import 'calendar_state.dart';

class CalendarBloc extends Bloc<CalendarEvent, CalendarState> {
  final ApiService apiService;

  CalendarBloc({required this.apiService}) : super(const CalendarState()) {
    on<CalendarEventsFetchRequested>(_onFetchEvents);
    on<CalendarEventDetailRequested>(_onFetchDetail);
    on<CalendarEventCreateRequested>(_onCreateEvent);
    on<CalendarEventUpdateRequested>(_onUpdateEvent);
    on<CalendarEventStatusUpdateRequested>(_onUpdateStatus);
    on<CalendarSiteCheckInRequested>(_onSiteCheckIn);
    on<CalendarEventDeleteRequested>(_onDeleteEvent);
    on<CalendarStateCleared>(_onClearState);
  }

  Future<void> _onFetchEvents(
    CalendarEventsFetchRequested event,
    Emitter<CalendarState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoading: !event.silent,
        selectedStatusFilter: event.status,
        clearStatusFilter: event.status == null,
        selectedTypeFilter: event.eventType,
        clearTypeFilter: event.eventType == null,
        searchQuery: event.search ?? state.searchQuery,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final result = await apiService.listCalendarEvents(
        from: event.from,
        to: event.to,
        eventType: event.eventType,
        status: event.status,
        priority: event.priority,
        assigneeId: event.assigneeId,
        search: event.search,
      );

      emit(
        state.copyWith(
          isLoading: false,
          events: result.events,
          timeline: result.timeline,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: event.silent ? null : e.toString(),
        ),
      );
    }
  }

  Future<void> _onFetchDetail(
    CalendarEventDetailRequested event,
    Emitter<CalendarState> emit,
  ) async {
    emit(
      state.copyWith(
        processingEventId: event.eventId,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final detail = await apiService.getCalendarEventById(event.eventId);
      final updatedEvents = state.events
          .map((e) => e.id == detail.id ? detail : e)
          .toList();
      emit(
        state.copyWith(
          clearProcessingEvent: true,
          selectedEvent: detail,
          events: updatedEvents,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearProcessingEvent: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onCreateEvent(
    CalendarEventCreateRequested event,
    Emitter<CalendarState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final created = await apiService.createCalendarEvent(
        title: event.title,
        description: event.description,
        eventType: event.eventType,
        status: event.status,
        priority: event.priority,
        startAt: event.startAt,
        endAt: event.endAt,
        isAllDay: event.isAllDay,
        location: event.location,
        clientName: event.clientName,
        clientPhone: event.clientPhone,
        assignees: event.assignees,
      );

      final refreshed = await apiService.listCalendarEvents(
        status: state.selectedStatusFilter,
        eventType: state.selectedTypeFilter,
        search: state.searchQuery.isEmpty ? null : state.searchQuery,
      );

      emit(
        state.copyWith(
          isSubmitting: false,
          events: refreshed.events,
          timeline: refreshed.timeline,
          successMessage: '"${created.title}" scheduled successfully',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateEvent(
    CalendarEventUpdateRequested event,
    Emitter<CalendarState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final updated = await apiService.updateCalendarEvent(
        event.eventId,
        event.updates,
      );

      final refreshed = await apiService.listCalendarEvents(
        status: state.selectedStatusFilter,
        eventType: state.selectedTypeFilter,
        search: state.searchQuery.isEmpty ? null : state.searchQuery,
      );

      emit(
        state.copyWith(
          isSubmitting: false,
          events: refreshed.events,
          timeline: refreshed.timeline,
          selectedEvent: updated,
          successMessage: '"${updated.title}" updated successfully',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateStatus(
    CalendarEventStatusUpdateRequested event,
    Emitter<CalendarState> emit,
  ) async {
    emit(
      state.copyWith(
        processingEventId: event.eventId,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      await apiService.updateCalendarEventStatus(event.eventId, event.status);
      final refreshed = await apiService.listCalendarEvents(
        status: state.selectedStatusFilter,
        eventType: state.selectedTypeFilter,
        search: state.searchQuery.isEmpty ? null : state.searchQuery,
      );

      emit(
        state.copyWith(
          clearProcessingEvent: true,
          events: refreshed.events,
          timeline: refreshed.timeline,
          successMessage: 'Event status updated',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearProcessingEvent: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSiteCheckIn(
    CalendarSiteCheckInRequested event,
    Emitter<CalendarState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final updated = await apiService.checkInAtShootSite(
        eventId: event.eventId,
        locationName: event.locationName,
        latitude: event.latitude,
        longitude: event.longitude,
        status: event.status,
        notes: event.notes,
        sitePhotos: event.sitePhotos,
      );

      final refreshed = await apiService.listCalendarEvents(
        status: state.selectedStatusFilter,
        eventType: state.selectedTypeFilter,
        search: state.searchQuery.isEmpty ? null : state.searchQuery,
      );

      emit(
        state.copyWith(
          isSubmitting: false,
          events: refreshed.events,
          timeline: refreshed.timeline,
          selectedEvent: updated,
          successMessage: 'Shoot location & site photo confirmed',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteEvent(
    CalendarEventDeleteRequested event,
    Emitter<CalendarState> emit,
  ) async {
    emit(
      state.copyWith(
        processingEventId: event.eventId,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final msg = await apiService.deleteCalendarEvent(event.eventId);
      final updatedList =
          state.events.where((e) => e.id != event.eventId).toList();
      emit(
        state.copyWith(
          clearProcessingEvent: true,
          events: updatedList,
          clearSelectedEvent: true,
          successMessage: msg,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearProcessingEvent: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onClearState(
    CalendarStateCleared event,
    Emitter<CalendarState> emit,
  ) {
    emit(const CalendarState());
  }
}
