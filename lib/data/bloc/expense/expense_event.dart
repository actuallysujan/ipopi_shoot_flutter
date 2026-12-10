import 'package:equatable/equatable.dart';

import '../../models/expense_model.dart';

sealed class ExpenseEvent extends Equatable {
  const ExpenseEvent();

  @override
  List<Object?> get props => [];
}

/// Fetches the expense list (`GET /expenses`), pending approvals queue, and
/// aggregated summary (`GET /expenses/summary`).
class ExpensesFetchRequested extends ExpenseEvent {
  final String? status;
  final String? category;
  final String? designation;
  final String? shootEventId;
  final String? search;
  final bool silent;
  final bool includeSummary;

  const ExpensesFetchRequested({
    this.status,
    this.category,
    this.designation,
    this.shootEventId,
    this.search,
    this.silent = false,
    this.includeSummary = true,
  });

  @override
  List<Object?> get props => [
        status,
        category,
        designation,
        shootEventId,
        search,
        silent,
        includeSummary,
      ];
}

class ExpenseSummaryFetchRequested extends ExpenseEvent {
  final String? category;
  final String? designation;

  const ExpenseSummaryFetchRequested({
    this.category,
    this.designation,
  });

  @override
  List<Object?> get props => [category, designation];
}

class ExpenseDetailFetchRequested extends ExpenseEvent {
  final String expenseId;

  const ExpenseDetailFetchRequested(this.expenseId);

  @override
  List<Object?> get props => [expenseId];
}

class UserExpenseLedgerFetchRequested extends ExpenseEvent {
  final String userId;
  final String? status;
  final String? category;

  const UserExpenseLedgerFetchRequested({
    required this.userId,
    this.status,
    this.category,
  });

  @override
  List<Object?> get props => [userId, status, category];
}

class ExpenseCreateRequested extends ExpenseEvent {
  final String title;
  final String? description;
  final String category;
  final double amount;
  final String currency;
  final DateTime expenseDate;
  final String? shootEventId;
  final String? designation;
  final List<PickedBillFile> bills;

  const ExpenseCreateRequested({
    required this.title,
    this.description,
    required this.category,
    required this.amount,
    this.currency = 'INR',
    required this.expenseDate,
    this.shootEventId,
    this.designation,
    required this.bills,
  });

  @override
  List<Object?> get props => [
        title,
        description,
        category,
        amount,
        currency,
        expenseDate,
        shootEventId,
        designation,
        bills,
      ];
}

class ExpenseUpdateRequested extends ExpenseEvent {
  final String expenseId;
  final String? title;
  final String? description;
  final String? category;
  final double? amount;
  final String? currency;
  final DateTime? expenseDate;
  final String? shootEventId;
  final List<PickedBillFile>? newBills;
  final bool replaceBills;

  const ExpenseUpdateRequested({
    required this.expenseId,
    this.title,
    this.description,
    this.category,
    this.amount,
    this.currency,
    this.expenseDate,
    this.shootEventId,
    this.newBills,
    this.replaceBills = false,
  });

  @override
  List<Object?> get props => [
        expenseId,
        title,
        description,
        category,
        amount,
        currency,
        expenseDate,
        shootEventId,
        newBills,
        replaceBills,
      ];
}

class ExpenseApproveRequested extends ExpenseEvent {
  final String expenseId;
  final String? comment;

  const ExpenseApproveRequested({
    required this.expenseId,
    this.comment,
  });

  @override
  List<Object?> get props => [expenseId, comment];
}

class ExpenseRejectRequested extends ExpenseEvent {
  final String expenseId;
  final String reason;

  const ExpenseRejectRequested({
    required this.expenseId,
    required this.reason,
  });

  @override
  List<Object?> get props => [expenseId, reason];
}

class ExpenseDeleteRequested extends ExpenseEvent {
  final String expenseId;

  const ExpenseDeleteRequested(this.expenseId);

  @override
  List<Object?> get props => [expenseId];
}

class ExpenseStateCleared extends ExpenseEvent {
  const ExpenseStateCleared();
}
