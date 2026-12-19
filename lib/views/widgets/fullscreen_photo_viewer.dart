import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/text_themes/app_text_themes.dart';
import 'app_loader.dart';

/// Reusable full-screen pinch-to-zoom viewer for site confirmation photographs
/// and expense bill receipts.
class FullscreenPhotoViewer extends StatelessWidget {
  final String imageUrl;
  final String? caption;

  const FullscreenPhotoViewer({
    super.key,
    required this.imageUrl,
    this.caption,
  });

  static Future<void> show(
    BuildContext context, {
    required String imageUrl,
    String? caption,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => FullscreenPhotoViewer(
        imageUrl: imageUrl,
        caption: caption,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: AppColors.black,
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.5,
                child: Image.network(
                  imageUrl,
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
                    'Unable to load photograph',
                    style: AppTextThemes.white14Medium,
                  ),
                ),
              ),
            ),
            if (caption != null && caption!.trim().isNotEmpty)
              Positioned(
                left: AppSizes.size16,
                right: AppSizes.size16,
                bottom: AppSizes.size20,
                child: Container(
                  padding: AppPadding.symmetric(
                    horizontal: AppSizes.size14,
                    vertical: AppSizes.size10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.black.withValues(alpha: 0.7),
                    borderRadius:
                        BorderRadius.circular(AppSizes.borderRadiusMd),
                  ),
                  child: Text(
                    caption!,
                    textAlign: TextAlign.center,
                    style: AppTextThemes.white12Regular,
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
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
