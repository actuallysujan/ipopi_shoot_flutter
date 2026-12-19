import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';

class UserState extends Equatable {
  final bool isLoading;
  final bool isLoadingLocations;
  final bool isSubmitting;
  final String? processingUserId;
  final List<UserModel> users;
  final List<UserModel> trackedUsers;
  final String? selectedRoleFilter;
  final String? selectedDesignationFilter;
  final String? selectedPresenceFilter;
  final bool? selectedActiveFilter;
  final String? errorMessage;
  final String? successMessage;

  const UserState({
    this.isLoading = false,
    this.isLoadingLocations = false,
    this.isSubmitting = false,
    this.processingUserId,
    this.users = const [],
    this.trackedUsers = const [],
    this.selectedRoleFilter,
    this.selectedDesignationFilter,
    this.selectedPresenceFilter,
    this.selectedActiveFilter,
    this.errorMessage,
    this.successMessage,
  });

  UserState copyWith({
    bool? isLoading,
    bool? isLoadingLocations,
    bool? isSubmitting,
    String? processingUserId,
    bool clearProcessingUser = false,
    List<UserModel>? users,
    List<UserModel>? trackedUsers,
    String? selectedRoleFilter,
    bool clearRoleFilter = false,
    String? selectedDesignationFilter,
    bool clearDesignationFilter = false,
    String? selectedPresenceFilter,
    bool clearPresenceFilter = false,
    bool? selectedActiveFilter,
    bool clearActiveFilter = false,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return UserState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingLocations: isLoadingLocations ?? this.isLoadingLocations,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      processingUserId: clearProcessingUser
          ? null
          : (processingUserId ?? this.processingUserId),
      users: users ?? this.users,
      trackedUsers: trackedUsers ?? this.trackedUsers,
      selectedRoleFilter: clearRoleFilter
          ? null
          : (selectedRoleFilter ?? this.selectedRoleFilter),
      selectedDesignationFilter: clearDesignationFilter
          ? null
          : (selectedDesignationFilter ?? this.selectedDesignationFilter),
      selectedPresenceFilter: clearPresenceFilter
          ? null
          : (selectedPresenceFilter ?? this.selectedPresenceFilter),
      selectedActiveFilter: clearActiveFilter
          ? null
          : (selectedActiveFilter ?? this.selectedActiveFilter),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isLoadingLocations,
        isSubmitting,
        processingUserId,
        users,
        trackedUsers,
        selectedRoleFilter,
        selectedDesignationFilter,
        selectedPresenceFilter,
        selectedActiveFilter,
        errorMessage,
        successMessage,
      ];
}
