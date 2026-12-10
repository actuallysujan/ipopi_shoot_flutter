import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../data/bloc/calendar/calendar_bloc.dart';
import '../../../data/bloc/expense/expense_bloc.dart';
import '../../../data/bloc/expense/expense_event.dart';
import '../../../data/bloc/expense/expense_state.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/role_badge.dart';
import 'expense_detail_sheet.dart';
import 'expense_review_dialogs.dart';
import 'expense_tile_card.dart';

/// Aggregated Expense Tracker Sheet (`GET /api/v1/expenses/summary`) showing
/// breakdowns by Crew Member, Designation (Photographer, Model, etc.), and Category.
class ExpenseSummarySheet extends StatelessWidget {
  final UserModel currentUser;

  const ExpenseSummarySheet({
    super.key,
    required this.currentUser,
  });

  static Future<void> show(
    BuildContext context, {
    required UserModel currentUser,
  }) {
    final expenseBloc = context.read<ExpenseBloc>()
      ..add(const ExpenseSummaryFetchRequested());
    final calendarBloc = context.read<CalendarBloc>();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<ExpenseBloc>.value(value: expenseBloc),
          BlocProvider<CalendarBloc>.value(value: calendarBloc),
        ],
        child: ExpenseSummarySheet(currentUser: currentUser),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return BlocBuilder<ExpenseBloc, ExpenseState>(
          builder: (context, state) {
            final summary = state.summary;

            return ListView(
              controller: scrollController,
              padding: AppPadding.ltrb(
                AppSizes.size20,
                AppSizes.size16,
                AppSizes.size20,
                AppSizes.size28,
              ),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: AppSizes.size4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(AppSizes.size4),
                    ),
                  ),
                ),
                AppSizes.heightSpace18,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Expense Analytics & Crew Ledger',
                      style: AppTextThemes.primary18Bold,
                    ),
                    if (state.isLoadingSummary)
                      const AppLoader(size: 18, strokeWidth: 2)
                    else
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                const Text(
                  'Tap any crew member below to open their individual expense ledger.',
                  style: AppTextThemes.secondary12Regular,
                ),
                AppSizes.heightSpace16,

                // 1. By Crew Member
                const Text(
                  'By Crew Member',
                  style: AppTextThemes.primary15Bold,
                ),
                AppSizes.heightSpace10,
                if (summary.byUser.isEmpty)
                  AppSurfaceCard(
                    padding: AppPadding.all(AppSizes.size16),
                    child: const Text(
                      'No crew expense records yet.',
                      style: AppTextThemes.secondary13Regular,
                    ),
                  )
                else
                  ...summary.byUser.map(
                    (row) => Padding(
                      padding: AppPadding.only(bottom: AppSizes.size10),
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(AppSizes.borderRadius),
                        onTap: row.user.id.isEmpty
                            ? null
                            : () => UserExpenseLedgerSheet.show(
                                  context,
                                  userId: row.user.id,
                                  userName: row.user.name,
                                  currentUser: currentUser,
                                ),
                        child: AppSurfaceCard(
                          padding: AppPadding.all(AppSizes.size14),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 19,
                                backgroundColor: AppColors.primaryYellowLight,
                                foregroundColor: AppColors.textPrimary,
                                child: Text(
                                  row.user.name.isNotEmpty
                                      ? row.user.name[0].toUpperCase()
                                      : '?',
                                  style: AppTextThemes.primary14Bold,
                                ),
                              ),
                              AppSizes.widthSpace12,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: AppSizes.size6,
                                      runSpacing: AppSizes.size4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          row.user.name.isNotEmpty
                                              ? row.user.name
                                              : 'Crew Member',
                                          style: AppTextThemes.primary14Bold,
                                        ),
                                        DesignationBadge(
                                          designation: row.user.designation,
                                        ),
                                      ],
                                    ),
                                    AppSizes.heightSpace4,
                                    Text(
                                      '${row.stats.totalCount} bills • Pending: ${ExpenseConstants.formatAmount(row.stats.pendingAmount)} • Approved: ${ExpenseConstants.formatAmount(row.stats.approvedAmount)}',
                                      style: AppTextThemes.secondary11Medium,
                                    ),
                                  ],
                                ),
                              ),
                              AppSizes.widthSpace8,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    ExpenseConstants.formatAmount(
                                      row.stats.totalAmount,
                                    ),
                                    style: AppTextThemes.primary14Bold,
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: AppSizes.size18,
                                    color: AppColors.textSecondary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                AppSizes.heightSpace14,

                // 2. By Designation
                if (summary.byDesignation.isNotEmpty) ...[
                  const Text(
                    'By Crew Designation',
                    style: AppTextThemes.primary15Bold,
                  ),
                  AppSizes.heightSpace10,
                  Wrap(
                    spacing: AppSizes.size10,
                    runSpacing: AppSizes.size10,
                    children: summary.byDesignation.map((d) {
                      return Container(
                        padding: AppPadding.symmetric(
                          horizontal: AppSizes.size14,
                          vertical: AppSizes.size10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.fieldFill,
                          borderRadius:
                              BorderRadius.circular(AppSizes.borderRadiusMd),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppDesignations.label(d.designation),
                              style: AppTextThemes.secondary12Medium,
                            ),
                            AppSizes.heightSpace4,
                            Text(
                              ExpenseConstants.formatAmount(d.stats.totalAmount),
                              style: AppTextThemes.primary15Bold,
                            ),
                            Text(
                              '${d.stats.totalCount} bills (${d.stats.pendingCount} pending)',
                              style: AppTextThemes.secondary11Regular,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  AppSizes.heightSpace18,
                ],

                // 3. By Category
                if (summary.byCategory.isNotEmpty) ...[
                  const Text(
                    'By Expense Category',
                    style: AppTextThemes.primary15Bold,
                  ),
                  AppSizes.heightSpace10,
                  Wrap(
                    spacing: AppSizes.size10,
                    runSpacing: AppSizes.size10,
                    children: summary.byCategory.map((c) {
                      return Container(
                        padding: AppPadding.symmetric(
                          horizontal: AppSizes.size14,
                          vertical: AppSizes.size10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.fieldFill,
                          borderRadius:
                              BorderRadius.circular(AppSizes.borderRadiusMd),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              ExpenseConstants.categoryLabel(c.category),
                              style: AppTextThemes.secondary12Medium,
                            ),
                            AppSizes.heightSpace4,
                            Text(
                              ExpenseConstants.formatAmount(c.stats.totalAmount),
                              style: AppTextThemes.primary15Bold,
                            ),
                            Text(
                              '${c.stats.totalCount} bills',
                              style: AppTextThemes.secondary11Regular,
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }
}

/// Per-User Expense Ledger Sheet (`GET /api/v1/expenses/users/:userId`).
class UserExpenseLedgerSheet extends StatelessWidget {
  final String userId;
  final String userName;
  final UserModel currentUser;

  const UserExpenseLedgerSheet({
    super.key,
    required this.userId,
    required this.userName,
    required this.currentUser,
  });

  static Future<void> show(
    BuildContext context, {
    required String userId,
    required String userName,
    required UserModel currentUser,
  }) {
    final expenseBloc = context.read<ExpenseBloc>()
      ..add(UserExpenseLedgerFetchRequested(userId: userId));
    final calendarBloc = context.read<CalendarBloc>();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<ExpenseBloc>.value(value: expenseBloc),
          BlocProvider<CalendarBloc>.value(value: calendarBloc),
        ],
        child: UserExpenseLedgerSheet(
          userId: userId,
          userName: userName,
          currentUser: currentUser,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canReview = AppRoles.canReviewExpenses(currentUser.role);

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return BlocBuilder<ExpenseBloc, ExpenseState>(
          builder: (context, state) {
            final ledger = state.activeUserLedger;

            return Padding(
              padding: AppPadding.symmetric(horizontal: AppSizes.size20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSizes.heightSpace12,
                  Center(
                    child: Container(
                      width: 40,
                      height: AppSizes.size4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(AppSizes.size4),
                      ),
                    ),
                  ),
                  AppSizes.heightSpace16,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$userName • Expense Ledger',
                              style: AppTextThemes.primary18Bold,
                            ),
                            if (ledger != null) ...[
                              AppSizes.heightSpace4,
                              Text(
                                'Total: ${ExpenseConstants.formatAmount(ledger.summary.totalAmount)} • Approved: ${ExpenseConstants.formatAmount(ledger.summary.approvedAmount)} • Pending: ${ExpenseConstants.formatAmount(ledger.summary.pendingAmount)}',
                                style: AppTextThemes.secondary12Medium,
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: AppSizes.size20),

                  Expanded(
                    child: state.isLoadingLedger
                        ? const Center(child: AppLoader(size: 28))
                        : (ledger == null || ledger.expenses.isEmpty)
                            ? const Center(
                                child: Text(
                                  'No expense bills recorded for this user yet.',
                                  style: AppTextThemes.secondary14Regular,
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                padding: AppPadding.only(
                                  bottom: AppSizes.size24,
                                ),
                                itemCount: ledger.expenses.length,
                                separatorBuilder: (_, _) =>
                                    AppSizes.heightSpace12,
                                itemBuilder: (context, index) {
                                  final exp = ledger.expenses[index];
                                  return ExpenseTileCard(
                                    expense: exp,
                                    canReview: canReview,
                                    isProcessing:
                                        state.processingExpenseId == exp.id,
                                    onTap: () => ExpenseDetailSheet.show(
                                      context,
                                      expense: exp,
                                      currentUser: currentUser,
                                    ),
                                    onApprove: () async {
                                      final ok = await ExpenseReviewDialogs
                                          .promptApprove(context, exp);
                                      if (ok && context.mounted) {
                                        context.read<ExpenseBloc>().add(
                                              UserExpenseLedgerFetchRequested(
                                                userId: userId,
                                              ),
                                            );
                                      }
                                    },
                                    onReject: () async {
                                      final ok = await ExpenseReviewDialogs
                                          .promptReject(context, exp);
                                      if (ok && context.mounted) {
                                        context.read<ExpenseBloc>().add(
                                              UserExpenseLedgerFetchRequested(
                                                userId: userId,
                                              ),
                                            );
                                      }
                                    },
                                  );
                                },
                              ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
