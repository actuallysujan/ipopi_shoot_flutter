import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_field.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../data/bloc/expense/expense_bloc.dart';
import '../../../data/bloc/expense/expense_event.dart';
import '../../../data/models/expense_model.dart';
import '../../widgets/app_button.dart';

/// Shared HR / Super Admin dialogs for approving or rejecting expenses.
/// Uses bounded [Dialog] + [SingleChildScrollView] (avoiding [AlertDialog]'s
/// `IntrinsicWidth` pass on `InputDecorator`) and disposes controllers safely
/// in `State.dispose()`.
abstract final class ExpenseReviewDialogs {
  static Future<bool> promptApprove(
    BuildContext context,
    ExpenseModel expense,
  ) async {
    final bloc = context.read<ExpenseBloc>();

    final note = await showDialog<String>(
      context: context,
      builder: (_) => _ApproveExpenseDialog(expense: expense),
    );

    if (note != null) {
      bloc.add(
        ExpenseApproveRequested(
          expenseId: expense.id,
          comment: note.isEmpty ? null : note,
        ),
      );
      return true;
    }
    return false;
  }

  static Future<bool> promptReject(
    BuildContext context,
    ExpenseModel expense,
  ) async {
    final bloc = context.read<ExpenseBloc>();

    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _RejectExpenseDialog(expense: expense),
    );

    if (reason != null && reason.isNotEmpty) {
      bloc.add(
        ExpenseRejectRequested(
          expenseId: expense.id,
          reason: reason,
        ),
      );
      return true;
    }
    return false;
  }
}

class _ApproveExpenseDialog extends StatefulWidget {
  final ExpenseModel expense;

  const _ApproveExpenseDialog({required this.expense});

  @override
  State<_ApproveExpenseDialog> createState() => _ApproveExpenseDialogState();
}

class _ApproveExpenseDialogState extends State<_ApproveExpenseDialog> {
  final TextEditingController _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final expense = widget.expense;

    return Dialog(
      insetPadding: AppPadding.symmetric(
        horizontal: AppSizes.size20,
        vertical: AppSizes.size24,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: AppPadding.all(AppSizes.size20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Approve Expense?',
                style: AppTextThemes.primary18Bold,
              ),
              AppSizes.heightSpace8,
              Text(
                'Approve "${expense.title}" (${ExpenseConstants.formatAmount(expense.amount, currency: expense.currency)}) submitted by ${expense.user?.name ?? 'Crew'}?',
                style: AppTextThemes.secondary13Regular,
              ),
              AppSizes.heightSpace16,
              AppTextField(
                label: 'Approval Note (Optional)',
                hintText: 'e.g. Verified bill receipt',
                controller: _commentCtrl,
                maxLines: 2,
                fieldType: AppFieldType.multiline,
              ),
              AppSizes.heightSpace20,
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Cancel',
                      style: AppTextThemes.secondary13Medium,
                    ),
                  ),
                  AppSizes.widthSpace8,
                  AppButton(
                    width: 118,
                    height: AppSizes.buttonHeightSm,
                    borderRadius: AppSizes.borderRadiusPill,
                    backgroundColor: AppColors.success,
                    textColor: AppColors.white,
                    label: 'Approve',
                    onPressed: () =>
                        Navigator.of(context).pop(_commentCtrl.text.trim()),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RejectExpenseDialog extends StatefulWidget {
  final ExpenseModel expense;

  const _RejectExpenseDialog({required this.expense});

  @override
  State<_RejectExpenseDialog> createState() => _RejectExpenseDialogState();
}

class _RejectExpenseDialogState extends State<_RejectExpenseDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_reasonCtrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final expense = widget.expense;

    return Dialog(
      insetPadding: AppPadding.symmetric(
        horizontal: AppSizes.size20,
        vertical: AppSizes.size24,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: AppPadding.all(AppSizes.size20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Reject Expense',
                  style: AppTextThemes.primary18Bold,
                ),
                AppSizes.heightSpace8,
                Text(
                  'Provide a reason for rejecting "${expense.title}" so the submitter can correct and resubmit it.',
                  style: AppTextThemes.secondary13Regular,
                ),
                AppSizes.heightSpace16,
                AppTextField(
                  label: 'Rejection Reason',
                  hintText:
                      'e.g. Incomplete bill photograph or missing GST date',
                  controller: _reasonCtrl,
                  isRequired: true,
                  maxLines: 2,
                  fieldType: AppFieldType.multiline,
                  validator: (val) {
                    if (val == null || val.trim().length < 2) {
                      return 'Please enter at least 2 characters';
                    }
                    return null;
                  },
                ),
                AppSizes.heightSpace20,
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Cancel',
                        style: AppTextThemes.secondary13Medium,
                      ),
                    ),
                    AppSizes.widthSpace8,
                    AppButton(
                      width: 115,
                      height: AppSizes.buttonHeightSm,
                      borderRadius: AppSizes.borderRadiusPill,
                      backgroundColor: AppColors.error,
                      textColor: AppColors.white,
                      label: 'Reject',
                      onPressed: _submit,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
