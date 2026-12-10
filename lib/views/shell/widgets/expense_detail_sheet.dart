import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/bloc/calendar/calendar_bloc.dart';
import '../../../data/bloc/expense/expense_bloc.dart';
import '../../../data/bloc/expense/expense_event.dart';
import '../../../data/bloc/expense/expense_state.dart';
import '../../../data/models/expense_model.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/role_badge.dart';
import '../../widgets/status_pill.dart';
import 'expense_form_sheet.dart';
import 'expense_review_dialogs.dart';

/// Detailed Expense & Bill Inspection Sheet (`GET /api/v1/expenses/:id`) with
/// pinch-to-zoom bill photo viewer and role-aware Approve / Reject / Edit / Delete.
class ExpenseDetailSheet extends StatelessWidget {
  final ExpenseModel initialExpense;
  final UserModel currentUser;

  const ExpenseDetailSheet({
    super.key,
    required this.initialExpense,
    required this.currentUser,
  });

  static Future<void> show(
    BuildContext context, {
    required ExpenseModel expense,
    required UserModel currentUser,
  }) {
    final expenseBloc = context.read<ExpenseBloc>()
      ..add(ExpenseDetailFetchRequested(expense.id));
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
        child: ExpenseDetailSheet(
          initialExpense: expense,
          currentUser: currentUser,
        ),
      ),
    );
  }

  (Color, Color) _statusPalette(String status) {
    switch (status) {
      case ExpenseConstants.statusApproved:
        return (AppColors.success, AppColors.successLight);
      case ExpenseConstants.statusRejected:
        return (AppColors.error, AppColors.errorLight);
      default:
        return (AppColors.warning, AppColors.warningLight);
    }
  }

  void _openFullScreenBill(
    BuildContext context,
    ExpenseBillAttachment bill,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: AppColors.black,
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: bill.isPdf
                    ? Padding(
                        padding: AppPadding.all(AppSizes.size24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.picture_as_pdf_outlined,
                              size: 56,
                              color: AppColors.primaryYellow,
                            ),
                            AppSizes.heightSpace12,
                            Text(
                              bill.fileName,
                              textAlign: TextAlign.center,
                              style: AppTextThemes.white14Medium,
                            ),
                            AppSizes.heightSpace8,
                            SelectableText(
                              bill.url,
                              textAlign: TextAlign.center,
                              style: AppTextThemes.white12Regular,
                            ),
                          ],
                        ),
                      )
                    : InteractiveViewer(
                        minScale: 0.8,
                        maxScale: 4.5,
                        child: Image.network(
                          bill.url,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const Center(
                              child: AppLoader(
                                color: AppColors.primaryYellow,
                                size: 30,
                              ),
                            );
                          },
                          errorBuilder: (_, _, _) => const Text(
                            'Unable to load bill image',
                            style: AppTextThemes.white14Medium,
                          ),
                        ),
                      ),
              ),
              Positioned(
                top: AppSizes.size12,
                right: AppSizes.size12,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.white,
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ExpenseModel expense) async {
    final bloc = context.read<ExpenseBloc>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Delete Expense?',
          style: AppTextThemes.primary18Bold,
        ),
        content: Text(
          'Delete "${expense.title}" and its uploaded bill photograph(s)? This cannot be undone.',
          style: AppTextThemes.secondary13Regular,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Cancel',
              style: AppTextThemes.secondary13Medium,
            ),
          ),
          AppButton(
            width: 110,
            height: AppSizes.buttonHeightSm,
            borderRadius: AppSizes.borderRadiusPill,
            backgroundColor: AppColors.error,
            textColor: AppColors.white,
            label: 'Delete',
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      bloc.add(ExpenseDeleteRequested(expense.id));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpenseBloc, ExpenseState>(
      builder: (context, state) {
        final liveFromList = state.expenses
            .where((e) => e.id == initialExpense.id)
            .firstOrNull;
        final expense = (state.activeDetailExpense?.id == initialExpense.id)
            ? state.activeDetailExpense!
            : (liveFromList ?? initialExpense);

        final (statusColor, statusBg) = _statusPalette(expense.status);
        final canReview = AppRoles.canReviewExpenses(currentUser.role);
        final isOwner = expense.userId == currentUser.id;
        final isSuperAdmin = currentUser.role == AppRoles.superAdmin;
        final canEdit = isOwner &&
            !expense.isApproved &&
            AppRoles.canSubmitExpenses(currentUser.role);
        final canDelete =
            isSuperAdmin || (isOwner && !expense.isApproved);
        final isProcessing = state.processingExpenseId == expense.id;

        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.5,
          maxChildSize: 0.94,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: AppPadding.ltrb(
                AppSizes.size24,
                AppSizes.size16,
                AppSizes.size24,
                AppSizes.size28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  AppSizes.heightSpace20,

                  // Header: Category, Status & Close
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Wrap(
                        spacing: AppSizes.size8,
                        runSpacing: AppSizes.size6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            ExpenseConstants.categoryLabel(expense.category)
                                .toUpperCase(),
                            style: AppTextThemes.secondary12Medium,
                          ),
                          StatusPill(
                            label: ExpenseConstants.statusLabel(expense.status),
                            color: statusColor,
                            backgroundColor: statusBg,
                          ),
                        ],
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
                  AppSizes.heightSpace8,

                  // Amount & Title
                  Text(
                    ExpenseConstants.formatAmount(
                      expense.amount,
                      currency: expense.currency,
                    ),
                    style: AppTextThemes.primary28Bold,
                  ),
                  AppSizes.heightSpace4,
                  Text(expense.title, style: AppTextThemes.primary18Bold),

                  if (expense.description.trim().isNotEmpty) ...[
                    AppSizes.heightSpace8,
                    Text(
                      expense.description,
                      style: AppTextThemes.secondary14Regular,
                    ),
                  ],

                  AppSizes.heightSpace18,

                  // Bill Photographs Gallery
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Attached Bill Photographs (${expense.bills.length})',
                        style: AppTextThemes.primary14Bold,
                      ),
                      if (state.isLoadingDetail)
                        const AppLoader(size: 16, strokeWidth: 2)
                      else
                        const Text(
                          'Tap to zoom',
                          style: AppTextThemes.secondary11Medium,
                        ),
                    ],
                  ),
                  AppSizes.heightSpace10,

                  if (expense.bills.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: AppPadding.all(AppSizes.size16),
                      decoration: BoxDecoration(
                        color: AppColors.fieldFill,
                        borderRadius:
                            BorderRadius.circular(AppSizes.borderRadiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        'No bill attachments available.',
                        style: AppTextThemes.secondary13Regular,
                      ),
                    )
                  else
                    SizedBox(
                      height: 170,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: expense.bills.length,
                        separatorBuilder: (_, _) => AppSizes.widthSpace12,
                        itemBuilder: (context, index) {
                          final bill = expense.bills[index];
                          return GestureDetector(
                            onTap: () => _openFullScreenBill(context, bill),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppSizes.borderRadiusMd,
                              ),
                              child: Container(
                                width: 150,
                                decoration: BoxDecoration(
                                  color: AppColors.fieldFill,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.borderRadiusMd,
                                  ),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: bill.isPdf
                                    ? Padding(
                                        padding:
                                            AppPadding.all(AppSizes.size12),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.picture_as_pdf_outlined,
                                              size: 36,
                                              color: AppColors.error,
                                            ),
                                            AppSizes.heightSpace8,
                                            Text(
                                              bill.fileName,
                                              maxLines: 2,
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTextThemes
                                                  .primary12Medium,
                                            ),
                                          ],
                                        ),
                                      )
                                    : Image.network(
                                        bill.url,
                                        fit: BoxFit.cover,
                                        loadingBuilder:
                                            (context, child, progress) {
                                          if (progress == null) return child;
                                          return const Center(
                                            child: AppLoader(
                                              size: 22,
                                              strokeWidth: 2,
                                            ),
                                          );
                                        },
                                        errorBuilder: (_, _, _) => const Center(
                                          child: Icon(
                                            Icons.broken_image_outlined,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  const Divider(height: AppSizes.size28),

                  // Details Rows
                  _MetaRow(
                    icon: Icons.person_outline_rounded,
                    label: 'Submitted By',
                    value: expense.user != null
                        ? '${expense.user!.name} (${expense.user!.email})'
                        : 'Crew Member',
                    trailing: DesignationBadge(
                      designation: expense.userDesignation,
                    ),
                  ),
                  AppSizes.heightSpace12,
                  _MetaRow(
                    icon: Icons.event_outlined,
                    label: 'Expense Date & Time',
                    value: expense.expenseDateTime?.formatted.isNotEmpty == true
                        ? expense.expenseDateTime!.formatted
                        : AppDateFormatter.formatDateTime(expense.expenseDate),
                  ),
                  if (expense.shootEvent != null &&
                      expense.shootEvent!.title.isNotEmpty) ...[
                    AppSizes.heightSpace12,
                    _MetaRow(
                      icon: Icons.videocam_outlined,
                      label: 'Linked Shoot',
                      value: expense.shootEvent!.location?.isNotEmpty == true
                          ? '${expense.shootEvent!.title} • ${expense.shootEvent!.location}'
                          : expense.shootEvent!.title,
                    ),
                  ],
                  if (expense.reviewedBy != null ||
                      (expense.reviewComment != null &&
                          expense.reviewComment!.isNotEmpty)) ...[
                    AppSizes.heightSpace12,
                    _MetaRow(
                      icon: Icons.verified_outlined,
                      label: expense.isRejected ? 'Rejected By' : 'Reviewed By',
                      value: [
                        if (expense.reviewedBy != null)
                          expense.reviewedBy!.name,
                        if (expense.reviewedDateTime?.formatted.isNotEmpty ==
                            true)
                          expense.reviewedDateTime!.formatted,
                        if (expense.reviewComment != null &&
                            expense.reviewComment!.isNotEmpty)
                          'Note: ${expense.reviewComment}',
                      ].join(' • '),
                    ),
                  ],

                  AppSizes.heightSpace24,

                  // HR / Super Admin Review Actions
                  if (canReview && !expense.isApproved) ...[
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            height: AppSizes.buttonHeight,
                            borderRadius: AppSizes.borderRadiusPill,
                            backgroundColor: AppColors.errorLight,
                            borderColor: AppColors.error,
                            textColor: AppColors.error,
                            isLoading: isProcessing,
                            icon: const Icon(
                              Icons.close_rounded,
                              size: AppSizes.size18,
                              color: AppColors.error,
                            ),
                            label: 'Reject Bill',
                            onPressed: () => ExpenseReviewDialogs.promptReject(
                              context,
                              expense,
                            ),
                          ),
                        ),
                        AppSizes.widthSpace12,
                        Expanded(
                          child: AppButton(
                            height: AppSizes.buttonHeight,
                            borderRadius: AppSizes.borderRadiusPill,
                            backgroundColor: AppColors.success,
                            textColor: AppColors.white,
                            isLoading: isProcessing,
                            icon: const Icon(
                              Icons.check_rounded,
                              size: AppSizes.size18,
                              color: AppColors.white,
                            ),
                            label: 'Approve Bill',
                            onPressed: () => ExpenseReviewDialogs.promptApprove(
                              context,
                              expense,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AppSizes.heightSpace12,
                  ],

                  // Submitter Edit / Delete Controls
                  if (canEdit || canDelete)
                    Row(
                      children: [
                        if (canEdit)
                          Expanded(
                            child: AppButton(
                              height: AppSizes.buttonHeightSm,
                              borderRadius: AppSizes.borderRadiusPill,
                              backgroundColor: AppColors.primaryYellow,
                              textStyle: AppTextThemes.primary13Bold,
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: AppSizes.size18,
                                color: AppColors.textPrimary,
                              ),
                              label: expense.isRejected
                                  ? 'Edit & Resubmit'
                                  : 'Edit Expense',
                              onPressed: () {
                                Navigator.of(context).pop();
                                ExpenseFormSheet.show(
                                  context,
                                  existingExpense: expense,
                                  currentUser: currentUser,
                                );
                              },
                            ),
                          ),
                        if (canEdit && canDelete) AppSizes.widthSpace12,
                        if (canDelete)
                          Expanded(
                            child: AppButton(
                              height: AppSizes.buttonHeightSm,
                              borderRadius: AppSizes.borderRadiusPill,
                              backgroundColor: AppColors.fieldFill,
                              borderColor: AppColors.border,
                              textColor: AppColors.error,
                              textStyle: AppTextThemes.error13Bold,
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: AppSizes.size18,
                                color: AppColors.error,
                              ),
                              label: 'Delete',
                              onPressed: isProcessing
                                  ? null
                                  : () => _confirmDelete(context, expense),
                            ),
                          ),
                      ],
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

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.fieldFill,
            borderRadius: BorderRadius.circular(AppSizes.size10),
          ),
          child: Icon(icon, size: AppSizes.size18, color: AppColors.textSecondary),
        ),
        AppSizes.widthSpace12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextThemes.secondary11Medium),
              AppSizes.heightSpace2,
              Text(value, style: AppTextThemes.primary13Medium),
            ],
          ),
        ),
        if (trailing != null) ...[
          AppSizes.widthSpace8,
          trailing!,
        ],
      ],
    );
  }
}
