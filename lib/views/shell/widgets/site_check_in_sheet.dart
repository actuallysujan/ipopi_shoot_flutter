import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_field.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/location_helper.dart';
import '../../../data/bloc/auth/auth_bloc.dart';
import '../../../data/bloc/auth/auth_event.dart';
import '../../../data/bloc/calendar/calendar_bloc.dart';
import '../../../data/bloc/calendar/calendar_event.dart';
import '../../../data/bloc/calendar/calendar_state.dart';
import '../../../data/models/calendar_event_model.dart';
import '../../../data/models/expense_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/photo_attachment_picker.dart';

/// Modal bottom sheet allowing an assigned User (`team_member`) or `super_admin`
/// to confirm shoot location & upload site confirmation photograph(s)
/// (`POST /api/v1/calendar/events/:id/check-in`).
class SiteCheckInSheet extends StatefulWidget {
  final CalendarEventModel? initialEvent;
  final List<CalendarEventModel> candidateShoots;

  const SiteCheckInSheet({
    super.key,
    this.initialEvent,
    this.candidateShoots = const [],
  });

  static Future<void> show(
    BuildContext context, {
    CalendarEventModel? event,
    List<CalendarEventModel> candidateShoots = const [],
  }) async {
    final calendarBloc = context.read<CalendarBloc>();
    final authBloc = context.read<AuthBloc>();

    final successMessage = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<CalendarBloc>.value(value: calendarBloc),
          BlocProvider<AuthBloc>.value(value: authBloc),
        ],
        child: SiteCheckInSheet(
          initialEvent: event,
          candidateShoots: candidateShoots,
        ),
      ),
    );

    if (successMessage != null && successMessage.isNotEmpty) {
      authBloc.add(const AuthProfileRefreshRequested());
      AppSnackbar.success(successMessage);
    }
  }

  @override
  State<SiteCheckInSheet> createState() => _SiteCheckInSheetState();
}

class _SiteCheckInSheetState extends State<SiteCheckInSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _locationCtrl;
  final TextEditingController _notesCtrl = TextEditingController();

  String? _selectedEventId;
  double? _latitude;
  double? _longitude;
  bool _isDetectingGps = false;
  List<PickedBillFile> _sitePhotos = [];
  bool _hasSubmitted = false;

  @override
  void initState() {
    super.initState();
    final target = widget.initialEvent ??
        (widget.candidateShoots.isNotEmpty
            ? widget.candidateShoots.first
            : null);
    _selectedEventId = target?.id;
    _locationCtrl = TextEditingController(text: target?.location ?? '');
  }

  @override
  void dispose() {
    _locationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _detectGps() async {
    setState(() => _isDetectingGps = true);
    final coords = await LocationHelper.detectCurrentCoordinates();
    if (!mounted) return;
    setState(() {
      _isDetectingGps = false;
      if (coords != null) {
        _latitude = coords.$1;
        _longitude = coords.$2;
        if (_locationCtrl.text.trim().isEmpty) {
          _locationCtrl.text =
              'GPS (${coords.$1.toStringAsFixed(5)}, ${coords.$2.toStringAsFixed(5)})';
        }
      }
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_selectedEventId == null || _selectedEventId!.isEmpty) {
      AppSnackbar.error('Please select the shoot you are checking into.');
      return;
    }

    if (_sitePhotos.isEmpty) {
      AppSnackbar.error(
        'Please attach at least one site photograph to confirm you are at the shoot location.',
      );
      return;
    }

    _hasSubmitted = true;
    context.read<CalendarBloc>().add(
          CalendarSiteCheckInRequested(
            eventId: _selectedEventId!,
            locationName: _locationCtrl.text.trim(),
            latitude: _latitude,
            longitude: _longitude,
            status: PresenceConstants.onSite,
            notes: _notesCtrl.text.trim(),
            sitePhotos: List.of(_sitePhotos),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final showShootSelector =
        widget.initialEvent == null && widget.candidateShoots.isNotEmpty;
    final shootMap = <String, String>{
      for (final s in widget.candidateShoots) s.id: s.title,
    };

    return BlocConsumer<CalendarBloc, CalendarState>(
      listenWhen: (prev, curr) =>
          _hasSubmitted && prev.isSubmitting && !curr.isSubmitting,
      listener: (context, state) {
        _hasSubmitted = false;
        if (state.successMessage != null && state.errorMessage == null) {
          Navigator.of(context).pop(state.successMessage);
        } else if (state.errorMessage != null) {
          AppSnackbar.error(state.errorMessage!);
        }
      },
      builder: (context, state) {
        final isSubmitting = state.isSubmitting;

        return PopScope(
          canPop: !isSubmitting,
          child: SingleChildScrollView(
            padding: AppPadding.bottomInset(
              bottomInset,
              h: AppSizes.size24,
              top: AppSizes.size16,
              extraBottom: AppSizes.size24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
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

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Shoot Site Check-In',
                                  style: AppTextThemes.primary20Bold,
                                ),
                                if (widget.initialEvent != null) ...[
                                  AppSizes.heightSpace2,
                                  Text(
                                    widget.initialEvent!.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextThemes.secondary12Medium,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: isSubmitting
                                ? null
                                : () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      AppSizes.heightSpace16,

                      if (showShootSelector) ...[
                        AppDropdown<String>(
                          label: 'Select Assigned Shoot',
                          hintText: 'Choose shoot',
                          value: _selectedEventId,
                          isRequired: true,
                          enabled: !isSubmitting,
                          items: shootMap.keys.toList(),
                          itemLabelBuilder: (id) => shootMap[id] ?? id,
                          prefixIcon: const Icon(
                            Icons.videocam_outlined,
                            color: AppColors.textSecondary,
                            size: AppSizes.size18,
                          ),
                          onChanged: (val) {
                            if (val == null) return;
                            final matched = widget.candidateShoots
                                .where((s) => s.id == val)
                                .firstOrNull;
                            setState(() {
                              _selectedEventId = val;
                              if ((_locationCtrl.text.trim().isEmpty) &&
                                  matched?.location != null) {
                                _locationCtrl.text = matched!.location!;
                              }
                            });
                          },
                        ),
                        AppSizes.heightSpace14,
                      ],

                      // 1. Site Photo Confirmation (Required)
                      PhotoAttachmentPicker(
                        label: 'Site Confirmation Photo',
                        isRequired: true,
                        maxPhotos: PresenceConstants.maxSitePhotosPerCheckIn,
                        files: _sitePhotos,
                        enabled: !isSubmitting,
                        cameraButtonLabel: 'Capture Site Photo',
                        galleryButtonLabel: 'Select Photo',
                        onChanged: (next) => setState(() => _sitePhotos = next),
                      ),
                      AppSizes.heightSpace16,

                      // 2. Shoot Site Location + One-Tap GPS
                      AppTextField(
                        label: 'Shoot Location / Venue',
                        hintText: 'e.g. Mysore Palace North Gate / Studio A',
                        controller: _locationCtrl,
                        isRequired: true,
                        enabled: !isSubmitting,
                        prefixIcon: const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.textSecondary,
                          size: AppSizes.size20,
                        ),
                      ),
                      AppSizes.heightSpace10,

                      Row(
                        children: [
                          AppButton(
                            width: 170,
                            height: 36,
                            borderRadius: AppSizes.borderRadiusPill,
                            backgroundColor: AppColors.fieldFill,
                            borderColor: AppColors.border,
                            textStyle: AppTextThemes.primary12Bold,
                            isLoading: _isDetectingGps,
                            loadingLabel: 'Detecting...',
                            icon: const Icon(
                              Icons.my_location_rounded,
                              size: AppSizes.size16,
                              color: AppColors.primaryYellowText,
                            ),
                            label: _latitude != null
                                ? 'Refresh GPS'
                                : 'Attach Live GPS',
                            onPressed: isSubmitting ? null : _detectGps,
                          ),
                          if (_latitude != null && _longitude != null) ...[
                            AppSizes.widthSpace10,
                            Expanded(
                              child: Text(
                                '${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextThemes.secondary12Medium,
                              ),
                            ),
                          ],
                        ],
                      ),
                      AppSizes.heightSpace14,

                      AppTextField(
                        label: 'Site Notes (Optional)',
                        hintText: 'Lighting setup ready, arrived on location...',
                        controller: _notesCtrl,
                        fieldType: AppFieldType.multiline,
                        maxLines: 2,
                        enabled: !isSubmitting,
                      ),

                      AppSizes.heightSpace24,
                      AppButton(
                        label: 'Confirm Location & Upload Photo',
                        loadingLabel: 'Checking In...',
                        isLoading: isSubmitting,
                        height: AppSizes.buttonHeightLg,
                        borderRadius: AppSizes.borderRadiusPill,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
