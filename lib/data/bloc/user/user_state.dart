import 'package:equatable/equatable.dart';
import '../../models/user_model.dart';

class UserState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final String? processingUserId;
  final List<UserModel> users;
  final String? selectedRoleFilter;
  final String? selectedDesignationFilter;
  final bool? selectedActiveFilter;
  final String? errorMessage;
  final String? successMessage;

  const UserState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.processingUserId,
    this.users = const [],
    this.selectedRoleFilter,
    this.selectedDesignationFilter,
    this.selectedActiveFilter,
    this.errorMessage,
    this.successMessage,
  });

  UserState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? processingUserId,
    bool clearProcessingUser = false,
    List<UserModel>? users,
    String? selectedRoleFilter,
    bool clearRoleFilter = false,
    String? selectedDesignationFilter,
    bool clearDesignationFilter = false,
    bool? selectedActiveFilter,
    bool clearActiveFilter = false,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return UserState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      processingUserId: clearProcessingUser
          ? null
          : (processingUserId ?? this.processingUserId),
      users: users ?? this.users,
      selectedRoleFilter: clearRoleFilter
          ? null
          : (selectedRoleFilter ?? this.selectedRoleFilter),
      selectedDesignationFilter: clearDesignationFilter
          ? null
          : (selectedDesignationFilter ?? this.selectedDesignationFilter),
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
        isSubmitting,
        processingUserId,
        users,
        selectedRoleFilter,
        selectedDesignationFilter,
        selectedActiveFilter,
        errorMessage,
        successMessage,
      ];
}
