import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_field.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_surface_card.dart';

class ShootsTab extends StatefulWidget {
  const ShootsTab({super.key});

  @override
  State<ShootsTab> createState() => _ShootsTabState();
}

class _ShootsTabState extends State<ShootsTab> {
  static const List<String> _filters = [
    'All Shoots',
    'Scheduled',
    'In Progress',
    'Completed',
  ];

  final ValueNotifier<int> _selectedFilter = ValueNotifier<int>(0);
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _selectedFilter.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: AppPadding.all(AppSizes.size20),
          sliver: SliverList.list(
            children: [
              // Search Bar
              AppTextField(
                controller: _searchCtrl,
                hintText: 'Search shoots, locations, or crew...',
                borderRadius: AppSizes.borderRadiusPill,
                borderColor: AppColors.surfaceSubtle,
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.textSecondary,
                  size: AppSizes.size20,
                ),
              ),
              AppSizes.heightSpace16,

              // Smooth Status Filter Strip (ValueListenable avoids full tab rebuilds)
              ValueListenableBuilder<int>(
                valueListenable: _selectedFilter,
                builder: (context, activeIdx, _) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List<Widget>.generate(_filters.length, (i) {
                        final selected = i == activeIdx;
                        return Padding(
                          padding: AppPadding.only(right: AppSizes.size8),
                          child: ChoiceChip(
                            label: Text(_filters[i]),
                            selected: selected,
                            selectedColor: AppColors.primaryYellow,
                            backgroundColor: AppColors.fieldFill,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primaryYellow
                                  : AppColors.border,
                            ),
                            labelStyle: AppTextThemes.labelMedium.copyWith(
                              color: selected
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                            onSelected: (_) => _selectedFilter.value = i,
                          ),
                        );
                      }),
                    ),
                  );
                },
              ),
              AppSizes.heightSpace24,

              // Ready-to-wire Shoot Hub Card
              AppSurfaceCard(
                padding: AppPadding.symmetric(
                  horizontal: AppSizes.size24,
                  vertical: AppSizes.size32,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.primaryYellowLight,
                        borderRadius: BorderRadius.circular(AppSizes.size20),
                      ),
                      child: const Icon(
                        Icons.videocam_rounded,
                        size: AppSizes.size32,
                        color: AppColors.primaryYellowText,
                      ),
                    ),
                    AppSizes.heightSpace16,
                    const Text(
                      'No Shoots Scheduled Yet',
                      textAlign: TextAlign.center,
                      style: AppTextThemes.headlineMedium,
                    ),
                    AppSizes.heightSpace8,
                    const Text(
                      'Your production shoots, call sheets, and crew schedules will appear here as soon as shoot endpoints are added to ipopi-shoot.',
                      textAlign: TextAlign.center,
                      style: AppTextThemes.bodyMedium,
                    ),
                    AppSizes.heightSpace24,
                    AppButton(
                      width: 200,
                      height: AppSizes.buttonHeightSm,
                      borderRadius: AppSizes.borderRadiusPill,
                      label: 'Schedule Shoot',
                      icon: const Icon(
                        Icons.add_rounded,
                        size: AppSizes.size20,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () {
                        AppSnackbar.info(
                          'Shoot creation API will connect here once added on backend.',
                          title: 'Shoots Module',
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
