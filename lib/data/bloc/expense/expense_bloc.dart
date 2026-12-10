import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../models/expense_model.dart';
import '../../services/api_service.dart';
import 'expense_event.dart';
import 'expense_state.dart';

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  final ApiService apiService;

  ExpenseBloc({required this.apiService}) : super(const ExpenseState()) {
    on<ExpensesFetchRequested>(_onFetchExpenses);
    on<ExpenseSummaryFetchRequested>(_onFetchSummary);
    on<ExpenseDetailFetchRequested>(_onFetchDetail);
    on<UserExpenseLedgerFetchRequested>(_onFetchUserLedger);
    on<ExpenseCreateRequested>(_onCreateExpense);
    on<ExpenseUpdateRequested>(_onUpdateExpense);
    on<ExpenseApproveRequested>(_onApproveExpense);
    on<ExpenseRejectRequested>(_onRejectExpense);
    on<ExpenseDeleteRequested>(_onDeleteExpense);
    on<ExpenseStateCleared>(_onClearState);
  }

  Future<void> _onFetchExpenses(
    ExpensesFetchRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoading: !event.silent,
        selectedStatusFilter: event.status,
        clearStatusFilter: event.status == null,
        selectedCategoryFilter: event.category,
        clearCategoryFilter: event.category == null,
        selectedDesignationFilter: event.designation,
        clearDesignationFilter: event.designation == null,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final listFuture = apiService.listExpenses(
        status: event.status,
        category: event.category,
        designation: event.designation,
        shootEventId: event.shootEventId,
        search: event.search,
        limit: 50,
      );

      final pendingFuture =
          (event.status == null && event.category == null && event.designation == null)
              ? null
              : apiService.listExpenses(
                  status: ExpenseConstants.statusPending,
                  limit: 30,
                );

      final summaryFuture =
          event.includeSummary ? apiService.getExpenseSummary() : null;

      final pageResult = await listFuture;
      final pendingResult = pendingFuture != null
          ? (await pendingFuture).expenses
          : pageResult.expenses
              .where((e) => e.status == ExpenseConstants.statusPending)
              .toList();

      ExpenseSummaryModel nextSummary = state.summary;
      if (summaryFuture != null) {
        try {
          nextSummary = await summaryFuture;
        } catch (_) {}
      }

      emit(
        state.copyWith(
          isLoading: false,
          expenses: pageResult.expenses,
          pendingExpenses: pendingResult,
          summary: nextSummary,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onFetchSummary(
    ExpenseSummaryFetchRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(state.copyWith(isLoadingSummary: true, clearError: true));
    try {
      final summary = await apiService.getExpenseSummary(
        category: event.category,
        designation: event.designation,
      );
      emit(state.copyWith(isLoadingSummary: false, summary: summary));
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingSummary: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onFetchDetail(
    ExpenseDetailFetchRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(state.copyWith(isLoadingDetail: true, clearError: true));
    try {
      final detail = await apiService.getExpenseById(event.expenseId);
      final updatedList = state.expenses
          .map((e) => e.id == detail.id ? detail : e)
          .toList();
      emit(
        state.copyWith(
          isLoadingDetail: false,
          activeDetailExpense: detail,
          expenses: updatedList,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingDetail: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onFetchUserLedger(
    UserExpenseLedgerFetchRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoadingLedger: true,
        clearUserLedger: true,
        clearError: true,
      ),
    );
    try {
      final ledger = await apiService.getUserExpenseLedger(
        event.userId,
        status: event.status,
        category: event.category,
      );
      emit(
        state.copyWith(
          isLoadingLedger: false,
          activeUserLedger: ledger,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingLedger: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<(List<ExpenseModel>, List<ExpenseModel>, ExpenseSummaryModel)>
      _reloadCurrentAndSummary() async {
    final results = await Future.wait([
      apiService.listExpenses(
        status: state.selectedStatusFilter,
        category: state.selectedCategoryFilter,
        designation: state.selectedDesignationFilter,
        limit: 50,
      ),
      apiService.listExpenses(
        status: ExpenseConstants.statusPending,
        limit: 30,
      ),
      apiService.getExpenseSummary(),
    ]);

    final mainPage = results[0] as ExpensesPageResult;
    final pendingPage = results[1] as ExpensesPageResult;
    final summary = results[2] as ExpenseSummaryModel;
    return (mainPage.expenses, pendingPage.expenses, summary);
  }

  Future<void> _onCreateExpense(
    ExpenseCreateRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final created = await apiService.createExpense(
        title: event.title,
        description: event.description,
        category: event.category,
        amount: event.amount,
        currency: event.currency,
        expenseDate: event.expenseDate,
        shootEventId: event.shootEventId,
        designation: event.designation,
        bills: event.bills,
      );

      final (expenses, pending, summary) = await _reloadCurrentAndSummary();

      emit(
        state.copyWith(
          isSubmitting: false,
          expenses: expenses,
          pendingExpenses: pending,
          summary: summary,
          successMessage:
              'Expense "${created.title}" submitted for HR approval',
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

  Future<void> _onUpdateExpense(
    ExpenseUpdateRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final updated = await apiService.updateExpense(
        event.expenseId,
        title: event.title,
        description: event.description,
        category: event.category,
        amount: event.amount,
        currency: event.currency,
        expenseDate: event.expenseDate,
        shootEventId: event.shootEventId,
        newBills: event.newBills,
        replaceBills: event.replaceBills,
      );

      final (expenses, pending, summary) = await _reloadCurrentAndSummary();

      emit(
        state.copyWith(
          isSubmitting: false,
          expenses: expenses,
          pendingExpenses: pending,
          summary: summary,
          activeDetailExpense: updated,
          successMessage: 'Expense "${updated.title}" updated successfully',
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

  Future<void> _onApproveExpense(
    ExpenseApproveRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(
      state.copyWith(
        processingExpenseId: event.expenseId,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final approved = await apiService.approveExpense(
        event.expenseId,
        comment: event.comment,
      );

      final (expenses, pending, summary) = await _reloadCurrentAndSummary();

      emit(
        state.copyWith(
          clearProcessingExpense: true,
          expenses: expenses,
          pendingExpenses: pending,
          summary: summary,
          activeDetailExpense: approved,
          successMessage: 'Approved "${approved.title}"',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearProcessingExpense: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onRejectExpense(
    ExpenseRejectRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(
      state.copyWith(
        processingExpenseId: event.expenseId,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final rejected = await apiService.rejectExpense(
        event.expenseId,
        reason: event.reason,
      );

      final (expenses, pending, summary) = await _reloadCurrentAndSummary();

      emit(
        state.copyWith(
          clearProcessingExpense: true,
          expenses: expenses,
          pendingExpenses: pending,
          summary: summary,
          activeDetailExpense: rejected,
          successMessage: 'Rejected "${rejected.title}"',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearProcessingExpense: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onDeleteExpense(
    ExpenseDeleteRequested event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(
      state.copyWith(
        processingExpenseId: event.expenseId,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final msg = await apiService.deleteExpense(event.expenseId);
      final (expenses, pending, summary) = await _reloadCurrentAndSummary();

      emit(
        state.copyWith(
          clearProcessingExpense: true,
          expenses: expenses,
          pendingExpenses: pending,
          summary: summary,
          clearDetailExpense:
              state.activeDetailExpense?.id == event.expenseId,
          successMessage: msg,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          clearProcessingExpense: true,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onClearState(
    ExpenseStateCleared event,
    Emitter<ExpenseState> emit,
  ) {
    emit(const ExpenseState());
  }
}
