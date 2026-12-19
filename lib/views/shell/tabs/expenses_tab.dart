import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_field.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../data/bloc/auth/auth_bloc.dart';
import '../../../data/bloc/auth/auth_state.dart';
import '../../../data/bloc/expense/expense_bloc.dart';
import '../../../data/bloc/expense/expense_event.dart';
import '../../../data/bloc/expense/expense_state.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/app_surface_card.dart';
import '../widgets/expense_detail_sheet.dart';
import '../widgets/expense_form_sheet.dart';
import '../widgets/expense_review_dialogs.dart';
import '../widgets/expense_summary_sheet.dart';
import '../widgets/expense_tile_card.dart';

class ExpensesTab extends StatefulWidget {
  const ExpensesTab({super.key});

  @override
  State<ExpensesTab> createState() => _ExpensesTabState();
}

class _ExpensesTabState extends State<ExpensesTab> {
  static const List<(String, String?)> _statusFilters = [
    ('All Bills', null),
    ('Pending', ExpenseConstants.statusPending),
    ('Approved', ExpenseConstants.statusApproved),
    ('Rejected', ExpenseConstants.statusRejected),
  ];

  final TextEditingController _searchCtrl = TextEditingController();
  final ValueNotifier<String> _queryNotifier = ValueNotifier<String>('');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final eState = context.read<ExpenseBloc>().state;
        context.read<ExpenseBloc>().add(
              ExpensesFetchRequested(
                status: eState.selectedStatusFilter,
                category: eState.selectedCategoryFilter,
                silent: true,
              ),
            );
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _queryNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthBloc, AuthState, UserModel?>(
      selector: (s) => s.user,
      builder: (context, currentUser) {
        if (currentUser == null) {
          return AppSizes.shrink;
        }

        final canReview = AppRoles.canReviewExpenses(currentUser.role);
        final canSubmit = AppRoles.canSubmitExpenses(currentUser.role);

        return BlocBuilder<ExpenseBloc, ExpenseState>(
          builder: (context, state) {
            final totals = state.summary.totals;

            return RefreshIndicator(
              color: AppColors.textPrimary,
              backgroundColor: AppColors.primaryYellow,
              onRefresh: () async {
                context.read<ExpenseBloc>().add(
                      ExpensesFetchRequested(
                        status: state.selectedStatusFilter,
                        category: state.selectedCategoryFilter,
                      ),
                    );
              },
              child: ValueListenableBuilder<String>(
                valueListenable: _queryNotifier,
                builder: (context, query, _) {
                  final normalized = query.trim().toLowerCase();
                  final filtered = normalized.isEmpty
                      ? state.expenses
                      : state.expenses.where((e) {
                          return e.title.toLowerCase().contains(normalized) ||
                              e.description
                                  .toLowerCase()
                                  .contains(normalized) ||
                              (e.user?.name
                                      .toLowerCase()
                                      .contains(normalized) ??
                                  false) ||
                              (e.shootEvent?.title
                                      .toLowerCase()
                                      .contains(normalized) ??
                                  false);
                        }).toList();

                  return CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: AppPadding.ltrb(
                          AppSizes.size20,
                          AppSizes.size20,
                          AppSizes.size20,
                          AppSizes.size12,
                        ),
                        sliver: SliverList.list(
                          children: [
                            // 1. Live Expense Summary & Crew Ledger Banner
                            AppSurfaceCard(
                              padding: AppPadding.all(AppSizes.size16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              canReview
                                                  ? 'HR & Production Expense Tracker'
                                                  : 'Expense & Reimbursement Tracker',
                                              style: AppTextThemes.primary15Bold,
                                            ),
                                            AppSizes.heightSpace2,
                                            Text(
                                              '${totals.totalCount} total bills • ${ExpenseConstants.formatAmount(totals.totalAmount)}',
                                              style: AppTextThemes
                                                  .secondary12Regular,
                                            ),
                                          ],
                                        ),
                                      ),
                                      AppButton(
                                        width: 130,
                                        height: 36,
                                        borderRadius: AppSizes.borderRadiusPill,
                                        backgroundColor: AppColors.fieldFill,
                                        borderColor: AppColors.border,
                                        textStyle: AppTextThemes.primary12Bold,
                                        icon: const Icon(
                                          Icons.analytics_outlined,
                                          size: AppSizes.size16,
                                          color: AppColors.textPrimary,
                                        ),
                                        label: 'Crew Ledger',
                                        onPressed: () =>
                                            ExpenseSummarySheet.show(
                                          context,
                                          currentUser: currentUser,
                                        ),
                                      ),
                                    ],
                                  ),
                                  AppSizes.heightSpace14,
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _SummaryPillBox(
                                          label:
                                              'Pending (${totals.pendingCount})',
                                          value: ExpenseConstants.formatAmount(
                                            totals.pendingAmount,
                                          ),
                                          accent: AppColors.warning,
                                          bg: AppColors.warningLight,
                                        ),
                                      ),
                                      AppSizes.widthSpace8,
                                      Expanded(
                                        child: _SummaryPillBox(
                                          label:
                                              'Approved (${totals.approvedCount})',
                                          value: ExpenseConstants.formatAmount(
                                            totals.approvedAmount,
                                          ),
                                          accent: AppColors.success,
                                          bg: AppColors.successLight,
                                        ),
                                      ),
                                      AppSizes.widthSpace8,
                                      Expanded(
                                        child: _SummaryPillBox(
                                          label:
                                              'Rejected (${totals.rejectedCount})',
                                          value: ExpenseConstants.formatAmount(
                                            totals.rejectedAmount,
                                          ),
                                          accent: AppColors.error,
                                          bg: AppColors.errorLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            AppSizes.heightSpace14,

                            // 2. Header Row (+ Submit Expense CTA for Team Leader / Team Member only)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Bills (${filtered.length})',
                                  style: AppTextThemes.primary16Bold,
                                ),
                                if (canSubmit)
                                  AppButton(
                                    width: 158,
                                    height: AppSizes.buttonHeightSm,
                                    borderRadius: AppSizes.borderRadiusPill,
                                    textStyle: AppTextThemes.primary12Bold,
                                    icon: const Icon(
                                      Icons.add_a_photo_outlined,
                                      size: AppSizes.size16,
                                      color: AppColors.textPrimary,
                                    ),
                                    label: 'Submit Expense',
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () => ExpenseFormSheet.show(
                                              context,
                                              currentUser: currentUser,
                                            ),
                                  ),
                              ],
                            ),
                            AppSizes.heightSpace12,

                            // 3. Search Bar
                            AppTextField(
                              controller: _searchCtrl,
                              hintText:
                                  'Search bills, crew name, or shoot title...',
                              borderRadius: AppSizes.borderRadiusPill,
                              borderColor: AppColors.surfaceSubtle,
                              onChanged: (val) => _queryNotifier.value = val,
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.textSecondary,
                                size: AppSizes.size20,
                              ),
                            ),
                            AppSizes.heightSpace12,

                            // 4. Status Filter Chips
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _statusFilters.map((filter) {
                                  final label = filter.$1;
                                  final value = filter.$2;
                                  final selected =
                                      state.selectedStatusFilter == value;

                                  return Padding(
                                    padding:
                                        AppPadding.only(right: AppSizes.size8),
                                    child: ChoiceChip(
                                      label: Text(label),
                                      selected: selected,
                                      selectedColor: AppColors.primaryYellow,
                                      backgroundColor: AppColors.fieldFill,
                                      side: BorderSide(
                                        color: selected
                                            ? AppColors.primaryYellow
                                            : AppColors.border,
                                      ),
                                      labelStyle: selected
                                          ? AppTextThemes.primary13Medium
                                          : AppTextThemes.secondary13Medium,
                                      onSelected: (_) {
                                        context.read<ExpenseBloc>().add(
                                              ExpensesFetchRequested(
                                                status: value,
                                                category: state
                                                    .selectedCategoryFilter,
                                                includeSummary: false,
                                              ),
                                            );
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            AppSizes.heightSpace8,

                            // 5. Category Filter Chips
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  Padding(
                                    padding:
                                        AppPadding.only(right: AppSizes.size8),
                                    child: ChoiceChip(
                                      label: const Text('All Categories'),
                                      selected:
                                          state.selectedCategoryFilter == null,
                                      selectedColor:
                                          AppColors.primaryYellowLight,
                                      backgroundColor: AppColors.white,
                                      side: BorderSide(
                                        color: state.selectedCategoryFilter ==
                                                null
                                            ? AppColors.primaryYellowBorder
                                            : AppColors.border,
                                      ),
                                      labelStyle:
                                          state.selectedCategoryFilter == null
                                              ? AppTextThemes.primary12Bold
                                              : AppTextThemes.secondary12Medium,
                                      onSelected: (_) {
                                        context.read<ExpenseBloc>().add(
                                              ExpensesFetchRequested(
                                                status:
                                                    state.selectedStatusFilter,
                                                includeSummary: false,
                                              ),
                                            );
                                      },
                                    ),
                                  ),
                                  ...ExpenseConstants.categories.map((cat) {
                                    final selected =
                                        state.selectedCategoryFilter == cat;
                                    return Padding(
                                      padding: AppPadding.only(
                                        right: AppSizes.size8,
                                      ),
                                      child: ChoiceChip(
                                        label: Text(
                                          ExpenseConstants.categoryLabel(cat),
                                        ),
                                        selected: selected,
                                        selectedColor:
                                            AppColors.primaryYellowLight,
                                        backgroundColor: AppColors.white,
                                        side: BorderSide(
                                          color: selected
                                              ? AppColors.primaryYellowBorder
                                              : AppColors.border,
                                        ),
                                        labelStyle: selected
                                            ? AppTextThemes.primary12Bold
                                            : AppTextThemes.secondary12Medium,
                                        onSelected: (_) {
                                          context.read<ExpenseBloc>().add(
                                                ExpensesFetchRequested(
                                                  status: state
                                                      .selectedStatusFilter,
                                                  category:
                                                      selected ? null : cat,
                                                  includeSummary: false,
                                                ),
                                              );
                                        },
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (state.isLoading)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: AppLoader(size: 28)),
                        )
                      else if (filtered.isEmpty)
                        SliverPadding(
                          padding: AppPadding.ltrb(
                            AppSizes.size20,
                            AppSizes.size12,
                            AppSizes.size20,
                            AppSizes.size24,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: AppSurfaceCard(
                              padding: AppPadding.symmetric(
                                horizontal: AppSizes.size24,
                                vertical: AppSizes.size32,
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryYellowLight,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.size18,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.receipt_long_rounded,
                                      size: AppSizes.size28,
                                      color: AppColors.primaryYellowText,
                                    ),
                                  ),
                                  AppSizes.heightSpace14,
                                  Text(
                                    state.selectedStatusFilter ==
                                            ExpenseConstants.statusPending
                                        ? 'No Pending Approvals'
                                        : 'No Expense Bills Found',
                                    textAlign: TextAlign.center,
                                    style: AppTextThemes.primary18Bold,
                                  ),
                                  AppSizes.heightSpace6,
                                  Text(
                                    canReview
                                        ? 'Submitted crew travel, food, studio, and equipment bills will appear here for review.'
                                        : 'Upload complete bill photographs for travel, meals, props, or studio expenses.',
                                    textAlign: TextAlign.center,
                                    style: AppTextThemes.secondary13Regular,
                                  ),
                                  if (canSubmit) ...[
                                    AppSizes.heightSpace20,
                                    AppButton(
                                      width: 190,
                                      height: AppSizes.buttonHeightSm,
                                      borderRadius: AppSizes.borderRadiusPill,
                                      icon: const Icon(
                                        Icons.add_a_photo_outlined,
                                        size: AppSizes.size18,
                                        color: AppColors.textPrimary,
                                      ),
                                      label: 'Submit Expense Bill',
                                      onPressed: () => ExpenseFormSheet.show(
                                        context,
                                        currentUser: currentUser,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: AppPadding.ltrb(
                            AppSizes.size20,
                            AppSizes.size4,
                            AppSizes.size20,
                            AppSizes.size24,
                          ),
                          sliver: SliverList.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => AppSizes.heightSpace12,
                            itemBuilder: (context, index) {
                              final exp = filtered[index];
                              return RepaintBoundary(
                                child: ExpenseTileCard(
                                  expense: exp,
                                  canReview: canReview,
                                  isProcessing:
                                      state.processingExpenseId == exp.id,
                                  onTap: () => ExpenseDetailSheet.show(
                                    context,
                                    expense: exp,
                                    currentUser: currentUser,
                                  ),
                                  onApprove: () =>
                                      ExpenseReviewDialogs.promptApprove(
                                    context,
                                    exp,
                                  ),
                                  onReject: () =>
                                      ExpenseReviewDialogs.promptReject(
                                    context,
                                    exp,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _SummaryPillBox extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final Color bg;

  const _SummaryPillBox({
    required this.label,
    required this.value,
    required this.accent,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.symmetric(
        horizontal: AppSizes.size10,
        vertical: AppSizes.size10,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextThemes.primary14Bold,
          ),
          AppSizes.heightSpace2,
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextThemes.secondary11Medium,
          ),
        ],
      ),
    );
  }
}
