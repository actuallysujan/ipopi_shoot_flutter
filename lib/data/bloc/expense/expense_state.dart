import 'package:equatable/equatable.dart';

import '../../models/expense_model.dart';

class ExpenseState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final bool isLoadingSummary;
  final bool isLoadingLedger;
  final bool isLoadingDetail;
  final String? processingExpenseId;

  final List<ExpenseModel> expenses;
  final List<ExpenseModel> pendingExpenses;
  final ExpenseSummaryModel summary;
  final UserExpenseLedgerModel? activeUserLedger;
  final ExpenseModel? activeDetailExpense;

  final String? selectedStatusFilter;
  final String? selectedCategoryFilter;
  final String? selectedDesignationFilter;

  final String? errorMessage;
  final String? successMessage;

  const ExpenseState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.isLoadingSummary = false,
    this.isLoadingLedger = false,
    this.isLoadingDetail = false,
    this.processingExpenseId,
    this.expenses = const [],
    this.pendingExpenses = const [],
    this.summary = const ExpenseSummaryModel(),
    this.activeUserLedger,
    this.activeDetailExpense,
    this.selectedStatusFilter,
    this.selectedCategoryFilter,
    this.selectedDesignationFilter,
    this.errorMessage,
    this.successMessage,
  });

  ExpenseState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    bool? isLoadingSummary,
    bool? isLoadingLedger,
    bool? isLoadingDetail,
    String? processingExpenseId,
    bool clearProcessingExpense = false,
    List<ExpenseModel>? expenses,
    List<ExpenseModel>? pendingExpenses,
    ExpenseSummaryModel? summary,
    UserExpenseLedgerModel? activeUserLedger,
    bool clearUserLedger = false,
    ExpenseModel? activeDetailExpense,
    bool clearDetailExpense = false,
    String? selectedStatusFilter,
    bool clearStatusFilter = false,
    String? selectedCategoryFilter,
    bool clearCategoryFilter = false,
    String? selectedDesignationFilter,
    bool clearDesignationFilter = false,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return ExpenseState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLoadingSummary: isLoadingSummary ?? this.isLoadingSummary,
      isLoadingLedger: isLoadingLedger ?? this.isLoadingLedger,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      processingExpenseId: clearProcessingExpense
          ? null
          : (processingExpenseId ?? this.processingExpenseId),
      expenses: expenses ?? this.expenses,
      pendingExpenses: pendingExpenses ?? this.pendingExpenses,
      summary: summary ?? this.summary,
      activeUserLedger: clearUserLedger
          ? null
          : (activeUserLedger ?? this.activeUserLedger),
      activeDetailExpense: clearDetailExpense
          ? null
          : (activeDetailExpense ?? this.activeDetailExpense),
      selectedStatusFilter: clearStatusFilter
          ? null
          : (selectedStatusFilter ?? this.selectedStatusFilter),
      selectedCategoryFilter: clearCategoryFilter
          ? null
          : (selectedCategoryFilter ?? this.selectedCategoryFilter),
      selectedDesignationFilter: clearDesignationFilter
          ? null
          : (selectedDesignationFilter ?? this.selectedDesignationFilter),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        isLoadingSummary,
        isLoadingLedger,
        isLoadingDetail,
        processingExpenseId,
        expenses,
        pendingExpenses,
        summary,
        activeUserLedger,
        activeDetailExpense,
        selectedStatusFilter,
        selectedCategoryFilter,
        selectedDesignationFilter,
        errorMessage,
        successMessage,
      ];
}
