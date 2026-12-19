import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/text_themes/app_text_themes.dart';
import '../../core/utils/app_snackbar.dart';
import '../../data/models/expense_model.dart';
import 'app_button.dart';

/// Reusable Camera + Gallery multi-photo attachment picker strip with thumbnail
/// previews and remove badges.
class PhotoAttachmentPicker extends StatelessWidget {
  final String label;
  final bool isRequired;
  final int maxPhotos;
  final List<PickedBillFile> files;
  final bool enabled;
  final String cameraButtonLabel;
  final String galleryButtonLabel;
  final ValueChanged<List<PickedBillFile>> onChanged;

  const PhotoAttachmentPicker({
    super.key,
    required this.label,
    this.isRequired = false,
    this.maxPhotos = 3,
    required this.files,
    this.enabled = true,
    this.cameraButtonLabel = 'Take Photo',
    this.galleryButtonLabel = 'Gallery',
    required this.onChanged,
  });

  static final ImagePicker _picker = ImagePicker();

  String _inferMimeType(XFile file) {
    final explicit = file.mimeType?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      return explicit;
    }
    final lower = file.name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    if (lower.endsWith('.heif')) return 'image/heif';
    return 'image/jpeg';
  }

  Future<void> _pickCamera() async {
    if (files.length >= maxPhotos) {
      AppSnackbar.info('Maximum $maxPhotos photos allowed.');
      return;
    }
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 2200,
      );
      if (photo == null) return;
      final bytes = await photo.readAsBytes();
      final next = List<PickedBillFile>.from(files)
        ..add(
          PickedBillFile(
            fileName: photo.name.isNotEmpty
                ? photo.name
                : 'site_${DateTime.now().millisecondsSinceEpoch}.jpg',
            mimeType: _inferMimeType(photo),
            bytes: bytes,
          ),
        );
      onChanged(next);
    } catch (e) {
      AppSnackbar.error('Unable to capture photo: $e');
    }
  }

  Future<void> _pickGallery() async {
    final remaining = maxPhotos - files.length;
    if (remaining <= 0) {
      AppSnackbar.info('Maximum $maxPhotos photos allowed.');
      return;
    }
    try {
      final picked = await _picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 2200,
      );
      if (picked.isEmpty) return;

      final next = List<PickedBillFile>.from(files);
      for (final item in picked.take(remaining)) {
        final bytes = await item.readAsBytes();
        next.add(
          PickedBillFile(
            fileName: item.name.isNotEmpty
                ? item.name
                : 'site_${DateTime.now().millisecondsSinceEpoch}.jpg',
            mimeType: _inferMimeType(item),
            bytes: bytes,
          ),
        );
      }
      onChanged(next);
    } catch (e) {
      AppSnackbar.error('Unable to select photo: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text.rich(
              TextSpan(
                text: label,
                style: AppTextThemes.primary13Medium,
                children: [
                  if (isRequired)
                    const TextSpan(
                      text: ' *',
                      style: AppTextThemes.error13Bold,
                    ),
                ],
              ),
            ),
            Text(
              '${files.length}/$maxPhotos photos',
              style: AppTextThemes.secondary11Medium,
            ),
          ],
        ),
        AppSizes.heightSpace8,
        Row(
          children: [
            Expanded(
              child: AppButton(
                height: AppSizes.buttonHeightSm,
                borderRadius: AppSizes.borderRadiusMd,
                backgroundColor: AppColors.primaryYellowLight,
                borderColor: AppColors.primaryYellowBorder,
                textStyle: AppTextThemes.primary12Bold,
                icon: const Icon(
                  Icons.camera_alt_outlined,
                  size: AppSizes.size18,
                  color: AppColors.textPrimary,
                ),
                label: cameraButtonLabel,
                onPressed: enabled ? _pickCamera : null,
              ),
            ),
            AppSizes.widthSpace10,
            Expanded(
              child: AppButton(
                height: AppSizes.buttonHeightSm,
                borderRadius: AppSizes.borderRadiusMd,
                backgroundColor: AppColors.fieldFill,
                borderColor: AppColors.border,
                textStyle: AppTextThemes.primary12Bold,
                icon: const Icon(
                  Icons.photo_library_outlined,
                  size: AppSizes.size18,
                  color: AppColors.textPrimary,
                ),
                label: galleryButtonLabel,
                onPressed: enabled ? _pickGallery : null,
              ),
            ),
          ],
        ),
        if (files.isNotEmpty) ...[
          AppSizes.heightSpace12,
          SizedBox(
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: files.length,
              separatorBuilder: (_, _) => AppSizes.widthSpace10,
              itemBuilder: (context, index) {
                final item = files[index];
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadiusMd),
                      child: Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          color: AppColors.fieldFill,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Image.memory(
                          item.bytes,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: -4,
                      right: -4,
                      child: GestureDetector(
                        onTap: enabled
                            ? () {
                                final next = List<PickedBillFile>.from(files)
                                  ..removeAt(index);
                                onChanged(next);
                              }
                            : null,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
