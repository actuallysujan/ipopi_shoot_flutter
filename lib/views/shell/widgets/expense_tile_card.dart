import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/expense_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/role_badge.dart';
import '../../widgets/status_pill.dart';

class ExpenseTileCard extends StatelessWidget {
  final ExpenseModel expense;
  final bool canReview;
  final bool isProcessing;
  final VoidCallback onTap;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const ExpenseTileCard({
    super.key,
    required this.expense,
    required this.canReview,
    required this.isProcessing,
    required this.onTap,
    this.onApprove,
    this.onReject,
  });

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

  IconData _categoryIcon(String category) {
    switch (category) {
      case ExpenseConstants.catTravel:
        return Icons.directions_car_outlined;
      case ExpenseConstants.catFood:
        return Icons.restaurant_outlined;
      case ExpenseConstants.catAccommodation:
        return Icons.hotel_outlined;
      case ExpenseConstants.catEquipment:
        return Icons.camera_enhance_outlined;
      case ExpenseConstants.catProps:
        return Icons.category_outlined;
      case ExpenseConstants.catWardrobe:
        return Icons.checkroom_outlined;
      case ExpenseConstants.catMakeup:
        return Icons.face_retouching_natural_outlined;
      case ExpenseConstants.catStudio:
        return Icons.warehouse_outlined;
      default:
        return Icons.receipt_long_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final (statusColor, statusBg) = _statusPalette(expense.status);
    final firstBill = expense.bills.isNotEmpty ? expense.bills.first : null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.borderRadius),
      child: AppSurfaceCard(
        padding: AppPadding.all(AppSizes.size16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bill Photo Thumbnail or Category Icon
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primaryYellowLight,
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadiusMd),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: (firstBill != null &&
                            firstBill.url.isNotEmpty &&
                            !firstBill.isPdf)
                        ? Image.network(
                            firstBill.url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              _categoryIcon(expense.category),
                              color: AppColors.primaryYellowText,
                              size: AppSizes.size20,
                            ),
                          )
                        : Icon(
                            firstBill?.isPdf == true
                                ? Icons.picture_as_pdf_outlined
                                : _categoryIcon(expense.category),
                            color: AppColors.primaryYellowText,
                            size: AppSizes.size20,
                          ),
                  ),
                ),
                AppSizes.widthSpace12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSizes.size8,
                        runSpacing: AppSizes.size6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            ExpenseConstants.categoryLabel(expense.category)
                                .toUpperCase(),
                            style: AppTextThemes.secondary11Medium,
                          ),
                          StatusPill(
                            label: ExpenseConstants.statusLabel(expense.status),
                            color: statusColor,
                            backgroundColor: statusBg,
                          ),
                          if (expense.bills.isNotEmpty)
                            Container(
                              padding: AppPadding.symmetric(
                                horizontal: AppSizes.size8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.fieldFill,
                                borderRadius:
                                    BorderRadius.circular(AppSizes.size20),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.attachment_rounded,
                                    size: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                  AppSizes.widthSpace4,
                                  Text(
                                    '${expense.bills.length} ${expense.bills.length == 1 ? 'bill' : 'bills'}',
                                    style: AppTextThemes.secondary11Medium,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      AppSizes.heightSpace6,
                      Text(
                        expense.title,
                        style: AppTextThemes.primary15Bold,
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
                        expense.amount,
                        currency: expense.currency,
                      ),
                      style: AppTextThemes.primary16Bold,
                    ),
                    AppSizes.heightSpace2,
                    Text(
                      expense.expenseDateTime?.date.isNotEmpty == true
                          ? expense.expenseDateTime!.date
                          : AppDateFormatter.formatDateTime(
                              expense.expenseDate,
                              isAllDay: true,
                            ),
                      style: AppTextThemes.secondary11Regular,
                    ),
                  ],
                ),
              ],
            ),
            AppSizes.heightSpace10,

            // Submitter & Linked Shoot Metadata
            Wrap(
              spacing: AppSizes.size8,
              runSpacing: AppSizes.size6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (expense.user != null && expense.user!.name.isNotEmpty) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: AppSizes.size14,
                        color: AppColors.textSecondary,
                      ),
                      AppSizes.widthSpace4,
                      Text(
                        expense.user!.name,
                        style: AppTextThemes.secondary12Medium,
                      ),
                    ],
                  ),
                ],
                DesignationBadge(designation: expense.userDesignation),
                if (expense.shootEvent != null &&
                    expense.shootEvent!.title.isNotEmpty)
                  Container(
                    padding: AppPadding.symmetric(
                      horizontal: AppSizes.size8,
                      vertical: AppSizes.size4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryYellowLight,
                      borderRadius: BorderRadius.circular(AppSizes.size20),
                      border: Border.all(color: AppColors.primaryYellowBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.videocam_outlined,
                          size: 13,
                          color: AppColors.primaryYellowText,
                        ),
                        AppSizes.widthSpace4,
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 160),
                          child: Text(
                            expense.shootEvent!.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextThemes.primary11Medium,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            if (expense.reviewComment != null &&
                expense.reviewComment!.trim().isNotEmpty) ...[
              AppSizes.heightSpace10,
              Container(
                width: double.infinity,
                padding: AppPadding.symmetric(
                  horizontal: AppSizes.size10,
                  vertical: AppSizes.size8,
                ),
                decoration: BoxDecoration(
                  color: expense.isRejected
                      ? AppColors.errorLight
                      : AppColors.fieldFill,
                  borderRadius: BorderRadius.circular(AppSizes.borderRadiusSm),
                  border: Border.all(
                    color: expense.isRejected
                        ? AppColors.error.withValues(alpha: 0.3)
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  '${expense.isRejected ? 'Rejection Reason' : 'Review Note'}: ${expense.reviewComment!}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextThemes.secondary12Regular,
                ),
              ),
            ],

            // Inline HR / Super Admin Approval Controls
            if (canReview && expense.isPending) ...[
              AppSizes.heightSpace12,
              const Divider(height: 1),
              AppSizes.heightSpace12,
              if (isProcessing)
                const Center(
                  child: Padding(
                    padding: AppPadding.zero,
                    child: AppLoader(size: AppSizes.size20, strokeWidth: 2),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        height: 36,
                        borderRadius: AppSizes.borderRadiusPill,
                        backgroundColor: AppColors.errorLight,
                        borderColor: AppColors.error,
                        textColor: AppColors.error,
                        textStyle: AppTextThemes.error13Bold,
                        icon: const Icon(
                          Icons.close_rounded,
                          size: AppSizes.size16,
                          color: AppColors.error,
                        ),
                        label: 'Reject',
                        onPressed: onReject,
                      ),
                    ),
                    AppSizes.widthSpace10,
                    Expanded(
                      child: AppButton(
                        height: 36,
                        borderRadius: AppSizes.borderRadiusPill,
                        backgroundColor: AppColors.success,
                        textColor: AppColors.white,
                        textStyle: AppTextThemes.white14Medium,
                        icon: const Icon(
                          Icons.check_rounded,
                          size: AppSizes.size16,
                          color: AppColors.white,
                        ),
                        label: 'Approve',
                        onPressed: onApprove,
                      ),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
