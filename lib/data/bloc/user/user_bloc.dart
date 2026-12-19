import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../services/api_service.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final ApiService apiService;

  UserBloc({required this.apiService}) : super(const UserState()) {
    on<UsersFetchRequested>(_onFetchUsers);
    on<TrackedLocationsFetchRequested>(_onFetchTrackedLocations);
    on<MyLocationStatusUpdateRequested>(_onUpdateMyLocationStatus);
    on<HrUserCreateRequested>(_onCreateHrUser);
    on<TeamLeaderCreateRequested>(_onCreateTeamLeader);
    on<TeamMemberCreateRequested>(_onCreateTeamMember);
    on<UserDesignationUpdateRequested>(_onUpdateDesignation);
    on<UserDeactivateRequested>(_onDeactivateUser);
    on<UserActivateRequested>(_onActivateUser);
    on<UserDeleteRequested>(_onDeleteUser);
    on<UsersStateCleared>(_onClearState);
  }

  Future<void> _onFetchUsers(
    UsersFetchRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoading: true,
        selectedRoleFilter: event.role,
        clearRoleFilter: event.role == null,
        selectedDesignationFilter: event.designation,
        clearDesignationFilter: event.designation == null,
        selectedActiveFilter: event.isActive,
        clearActiveFilter: event.isActive == null,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final users = await apiService.listUsers(
        role: event.role,
        designation: event.designation,
        isActive: event.isActive,
        teamLeaderId: event.teamLeaderId,
      );
      emit(state.copyWith(isLoading: false, users: users));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onFetchTrackedLocations(
    TrackedLocationsFetchRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoadingLocations: !event.silent,
        selectedPresenceFilter: event.presenceStatus,
        clearPresenceFilter: event.presenceStatus == null,
        clearError: true,
      ),
    );

    try {
      final tracked = await apiService.trackUserLocations(
        role: event.role,
        designation: event.designation,
        presenceStatus: event.presenceStatus,
        shootEventId: event.shootEventId,
      );
      emit(
        state.copyWith(
          isLoadingLocations: false,
          trackedUsers: tracked,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingLocations: false,
          errorMessage: event.silent ? null : e.toString(),
        ),
      );
    }
  }

  Future<void> _onUpdateMyLocationStatus(
    MyLocationStatusUpdateRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final updatedMe = await apiService.updateMyLocationAndStatus(
        locationName: event.locationName,
        latitude: event.latitude,
        longitude: event.longitude,
        status: event.status,
        shootEventId: event.shootEventId,
        sitePhotos: event.sitePhotos,
      );

      final updatedTracked = state.trackedUsers
          .map((u) => u.id == updatedMe.id ? updatedMe : u)
          .toList();
      final updatedUsers = state.users
          .map((u) => u.id == updatedMe.id ? updatedMe : u)
          .toList();

      emit(
        state.copyWith(
          isSubmitting: false,
          trackedUsers: updatedTracked,
          users: updatedUsers,
          successMessage: 'Location and live status updated successfully',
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

  Future<void> _onCreateHrUser(
    HrUserCreateRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final created = await apiService.createHr(
        name: event.name,
        email: event.email,
        password: event.password,
        phone: event.phone,
        designation: event.designation,
      );
      final refreshed = await apiService.listUsers(
        role: state.selectedRoleFilter,
        designation: state.selectedDesignationFilter,
        isActive: state.selectedActiveFilter,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          users: refreshed,
          successMessage: 'HR user "${created.name}" created successfully',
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

  Future<void> _onCreateTeamLeader(
    TeamLeaderCreateRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final created = await apiService.createTeamLeader(
        name: event.name,
        email: event.email,
        password: event.password,
        phone: event.phone,
        designation: event.designation,
      );
      final refreshed = await apiService.listUsers(
        role: state.selectedRoleFilter,
        designation: state.selectedDesignationFilter,
        isActive: state.selectedActiveFilter,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          users: refreshed,
          successMessage: 'Team Leader "${created.name}" created successfully',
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

  Future<void> _onCreateTeamMember(
    TeamMemberCreateRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final created = await apiService.createTeamMember(
        name: event.name,
        email: event.email,
        password: event.password,
        phone: event.phone,
        designation: event.designation,
        teamLeaderId: event.teamLeaderId,
      );
      final refreshed = await apiService.listUsers(
        role: state.selectedRoleFilter,
        designation: state.selectedDesignationFilter,
        isActive: state.selectedActiveFilter,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          users: refreshed,
          successMessage: 'User "${created.name}" created successfully',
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

  Future<void> _onUpdateDesignation(
    UserDesignationUpdateRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(
      state.copyWith(
        processingUserId: event.userId,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final updated = await apiService.updateUserDesignation(
        userId: event.userId,
        designation: event.designation,
      );
      final refreshed = await apiService.listUsers(
        role: state.selectedRoleFilter,
        designation: state.selectedDesignationFilter,
        isActive: state.selectedActiveFilter,
      );
      emit(
        state.copyWith(
          clearProcessingUser: true,
          users: refreshed,
          successMessage:
              '${updated.name} updated to ${AppDesignations.label(updated.designation)}',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearProcessingUser: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeactivateUser(
    UserDeactivateRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(
      state.copyWith(
        processingUserId: event.userId,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final updated = await apiService.deactivateUser(event.userId);
      final refreshed = await apiService.listUsers(
        role: state.selectedRoleFilter,
        designation: state.selectedDesignationFilter,
        isActive: state.selectedActiveFilter,
      );
      emit(
        state.copyWith(
          clearProcessingUser: true,
          users: refreshed,
          successMessage: '${updated.name} deactivated successfully',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearProcessingUser: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onActivateUser(
    UserActivateRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(
      state.copyWith(
        processingUserId: event.userId,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final updated = await apiService.activateUser(event.userId);
      final refreshed = await apiService.listUsers(
        role: state.selectedRoleFilter,
        designation: state.selectedDesignationFilter,
        isActive: state.selectedActiveFilter,
      );
      emit(
        state.copyWith(
          clearProcessingUser: true,
          users: refreshed,
          successMessage: '${updated.name} reactivated successfully',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearProcessingUser: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteUser(
    UserDeleteRequested event,
    Emitter<UserState> emit,
  ) async {
    emit(
      state.copyWith(
        processingUserId: event.userId,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final msg = await apiService.deleteUser(event.userId);
      final updatedList =
          state.users.where((u) => u.id != event.userId).toList();
      emit(
        state.copyWith(
          clearProcessingUser: true,
          users: updatedList,
          successMessage: msg,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearProcessingUser: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onClearState(
    UsersStateCleared event,
    Emitter<UserState> emit,
  ) {
    emit(const UserState());
  }
}
