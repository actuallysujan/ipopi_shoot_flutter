import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_field.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/bloc/calendar/calendar_bloc.dart';
import '../../../data/bloc/calendar/calendar_event.dart';
import '../../../data/bloc/calendar/calendar_state.dart';
import '../../../data/models/calendar_event_model.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';

/// Smooth, keyboard-aware modal bottom sheet for creating or editing a Shoot / Calendar Event.
class EventFormSheet extends StatefulWidget {
  final CalendarEventModel? existingEvent;
  final UserModel currentUser;
  final List<UserModel> assignableUsers;

  const EventFormSheet({
    super.key,
    this.existingEvent,
    required this.currentUser,
    required this.assignableUsers,
  });

  static Future<void> show(
    BuildContext context, {
    CalendarEventModel? existingEvent,
    required UserModel currentUser,
    required List<UserModel> assignableUsers,
  }) async {
    final calendarBloc = context.read<CalendarBloc>();
    final successMessage = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<CalendarBloc>.value(
        value: calendarBloc,
        child: EventFormSheet(
          existingEvent: existingEvent,
          currentUser: currentUser,
          assignableUsers: assignableUsers,
        ),
      ),
    );

    if (successMessage != null && successMessage.isNotEmpty) {
      AppSnackbar.success(successMessage);
    }
  }

  @override
  State<EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends State<EventFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _descriptionCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _clientNameCtrl;
  late final TextEditingController _clientPhoneCtrl;
  late final TextEditingController _startDisplayCtrl;
  late final TextEditingController _endDisplayCtrl;

  late String _eventType;
  late String _priority;
  late DateTime _startAt;
  late DateTime _endAt;
  late bool _isAllDay;
  late final Set<String> _selectedAssigneeIds;

  bool _hasSubmitted = false;

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existingEvent;
    final now = DateTime.now();
    final roundedStart = DateTime(now.year, now.month, now.day, now.hour + 1);

    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _descriptionCtrl = TextEditingController(text: e?.description ?? '');
    _locationCtrl = TextEditingController(text: e?.location ?? '');
    _clientNameCtrl = TextEditingController(text: e?.clientName ?? '');
    _clientPhoneCtrl = TextEditingController(text: e?.clientPhone ?? '');

    _eventType = e?.eventType ?? CalendarConstants.typeShoot;
    _priority = e?.priority ?? CalendarConstants.priorityMedium;
    _startAt = e?.startAt ?? roundedStart;
    _endAt = e?.endAt ?? _startAt.add(const Duration(hours: 2));
    _isAllDay = e?.isAllDay ?? false;

    _selectedAssigneeIds = e != null
        ? e.assignees.map((u) => u.id).toSet()
        : <String>{widget.currentUser.id};

    _startDisplayCtrl = TextEditingController(
      text: AppDateFormatter.formatDateTime(_startAt, isAllDay: _isAllDay),
    );
    _endDisplayCtrl = TextEditingController(
      text: AppDateFormatter.formatDateTime(_endAt, isAllDay: _isAllDay),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _locationCtrl.dispose();
    _clientNameCtrl.dispose();
    _clientPhoneCtrl.dispose();
    _startDisplayCtrl.dispose();
    _endDisplayCtrl.dispose();
    super.dispose();
  }

  void _syncDateTextControllers() {
    _startDisplayCtrl.text = AppDateFormatter.formatDateTime(
      _startAt,
      isAllDay: _isAllDay,
    );
    _endDisplayCtrl.text = AppDateFormatter.formatDateTime(
      _endAt,
      isAllDay: _isAllDay,
    );
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final initial = isStart ? _startAt : _endAt;
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2032),
    );
    if (pickedDate == null || !mounted) return;

    TimeOfDay pickedTime = TimeOfDay.fromDateTime(initial);
    if (!_isAllDay) {
      final timeResult = await showTimePicker(
        context: context,
        initialTime: pickedTime,
      );
      if (timeResult == null || !mounted) return;
      pickedTime = timeResult;
    }

    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      _isAllDay ? 0 : pickedTime.hour,
      _isAllDay ? 0 : pickedTime.minute,
    );

    setState(() {
      if (isStart) {
        _startAt = combined;
        if (_endAt.isBefore(_startAt)) {
          _endAt = _startAt.add(const Duration(hours: 2));
        }
      } else {
        _endAt = combined.isBefore(_startAt) ? _startAt : combined;
      }
      _syncDateTextControllers();
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_endAt.isBefore(_startAt)) {
      AppSnackbar.error('End date/time must be after start date/time.');
      return;
    }

    _hasSubmitted = true;
    final canAssignOthers = widget.currentUser.role == AppRoles.superAdmin ||
        widget.currentUser.role == AppRoles.teamLeader;
    final assignees = canAssignOthers && _selectedAssigneeIds.isNotEmpty
        ? _selectedAssigneeIds.toList()
        : <String>[widget.currentUser.id];

    final bloc = context.read<CalendarBloc>();
    if (_isEditing) {
      bloc.add(
        CalendarEventUpdateRequested(
          eventId: widget.existingEvent!.id,
          updates: {
            'title': _titleCtrl.text.trim(),
            'description': _descriptionCtrl.text.trim(),
            'eventType': _eventType,
            'priority': _priority,
            'startAt': _startAt.toUtc().toIso8601String(),
            'endAt': _endAt.toUtc().toIso8601String(),
            'isAllDay': _isAllDay,
            'location': _locationCtrl.text.trim().isEmpty
                ? null
                : _locationCtrl.text.trim(),
            'clientName': _clientNameCtrl.text.trim().isEmpty
                ? null
                : _clientNameCtrl.text.trim(),
            'clientPhone': _clientPhoneCtrl.text.trim().isEmpty
                ? null
                : _clientPhoneCtrl.text.trim(),
            'assignees': assignees,
          },
        ),
      );
    } else {
      bloc.add(
        CalendarEventCreateRequested(
          title: _titleCtrl.text,
          description: _descriptionCtrl.text,
          eventType: _eventType,
          priority: _priority,
          startAt: _startAt,
          endAt: _endAt,
          isAllDay: _isAllDay,
          location: _locationCtrl.text,
          clientName: _clientNameCtrl.text,
          clientPhone: _clientPhoneCtrl.text,
          assignees: assignees,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final canAssignOthers = widget.currentUser.role == AppRoles.superAdmin ||
        widget.currentUser.role == AppRoles.teamLeader;

    // Build candidate crew list (current user + active team users)
    final crewPool = <String, String>{
      widget.currentUser.id: '${widget.currentUser.name} (You)',
      for (final u in widget.assignableUsers.where((u) => u.isActive))
        u.id: u.name,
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
                          Text(
                            _isEditing ? 'Edit Shoot / Event' : 'Schedule Shoot',
                            style: AppTextThemes.primary20Bold,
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

                      AppTextField(
                        label: 'Event / Shoot Title',
                        hintText: 'e.g. Brand Campaign Product Shoot',
                        controller: _titleCtrl,
                        isRequired: true,
                        enabled: !isSubmitting,
                        prefixIcon: const Icon(
                          Icons.videocam_outlined,
                          color: AppColors.textSecondary,
                          size: AppSizes.size20,
                        ),
                      ),
                      AppSizes.heightSpace14,

                      Row(
                        children: [
                          Expanded(
                            child: AppDropdown<String>(
                              label: 'Type',
                              hintText: 'Type',
                              value: _eventType,
                              enabled: !isSubmitting,
                              items: CalendarConstants.eventTypes,
                              itemLabelBuilder: CalendarConstants.typeLabel,
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _eventType = val);
                                }
                              },
                            ),
                          ),
                          AppSizes.widthSpace12,
                          Expanded(
                            child: AppDropdown<String>(
                              label: 'Priority',
                              hintText: 'Priority',
                              value: _priority,
                              enabled: !isSubmitting,
                              items: CalendarConstants.priorities,
                              itemLabelBuilder: CalendarConstants.priorityLabel,
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _priority = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      AppSizes.heightSpace14,

                      AppTextField(
                        label: 'Start Date & Time',
                        hintText: 'Select start date & time',
                        controller: _startDisplayCtrl,
                        fieldType: AppFieldType.date,
                        isRequired: true,
                        enabled: !isSubmitting,
                        onTap: () => _pickDateTime(isStart: true),
                        prefixIcon: const Icon(
                          Icons.calendar_today_outlined,
                          color: AppColors.textSecondary,
                          size: AppSizes.size18,
                        ),
                      ),
                      AppSizes.heightSpace14,

                      AppTextField(
                        label: 'End Date & Time',
                        hintText: 'Select end date & time',
                        controller: _endDisplayCtrl,
                        fieldType: AppFieldType.date,
                        enabled: !isSubmitting,
                        onTap: () => _pickDateTime(isStart: false),
                        prefixIcon: const Icon(
                          Icons.event_available_outlined,
                          color: AppColors.textSecondary,
                          size: AppSizes.size18,
                        ),
                      ),
                      AppSizes.heightSpace10,

                      GestureDetector(
                        onTap: isSubmitting
                            ? null
                            : () {
                                setState(() {
                                  _isAllDay = !_isAllDay;
                                  _syncDateTextControllers();
                                });
                              },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: AppSizes.size20,
                              height: AppSizes.size20,
                              child: Checkbox(
                                value: _isAllDay,
                                activeColor: AppColors.primaryYellow,
                                checkColor: AppColors.textPrimary,
                                onChanged: isSubmitting
                                    ? null
                                    : (val) {
                                        setState(() {
                                          _isAllDay = val ?? false;
                                          _syncDateTextControllers();
                                        });
                                      },
                              ),
                            ),
                            AppSizes.widthSpace8,
                            const Text(
                              'All-day shoot / event',
                              style: AppTextThemes.primary13Medium,
                            ),
                          ],
                        ),
                      ),
                      AppSizes.heightSpace14,

                      AppTextField(
                        label: 'Location',
                        hintText: 'e.g. Studio B, Indiranagar',
                        controller: _locationCtrl,
                        enabled: !isSubmitting,
                        prefixIcon: const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.textSecondary,
                          size: AppSizes.size20,
                        ),
                      ),
                      AppSizes.heightSpace14,

                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Client Name',
                              hintText: 'Optional',
                              controller: _clientNameCtrl,
                              enabled: !isSubmitting,
                            ),
                          ),
                          AppSizes.widthSpace12,
                          Expanded(
                            child: AppTextField(
                              label: 'Client Phone',
                              hintText: 'Optional',
                              controller: _clientPhoneCtrl,
                              fieldType: AppFieldType.phone,
                              enabled: !isSubmitting,
                            ),
                          ),
                        ],
                      ),
                      AppSizes.heightSpace14,

                      AppTextField(
                        label: 'Call Sheet / Notes',
                        hintText: 'Equipment list, shot references, instructions...',
                        controller: _descriptionCtrl,
                        fieldType: AppFieldType.multiline,
                        maxLines: 3,
                        enabled: !isSubmitting,
                      ),

                      if (canAssignOthers && crewPool.isNotEmpty) ...[
                        AppSizes.heightSpace16,
                        const Text(
                          'Assign Shoot Crew',
                          style: AppTextThemes.primary13Medium,
                        ),
                        AppSizes.heightSpace8,
                        Wrap(
                          spacing: AppSizes.size8,
                          runSpacing: AppSizes.size8,
                          children: crewPool.entries.map((entry) {
                            final isSelected =
                                _selectedAssigneeIds.contains(entry.key);
                            return FilterChip(
                              label: Text(entry.value),
                              selected: isSelected,
                              selectedColor: AppColors.primaryYellow,
                              backgroundColor: AppColors.fieldFill,
                              checkmarkColor: AppColors.textPrimary,
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.primaryYellow
                                    : AppColors.border,
                              ),
                              labelStyle: isSelected
                                  ? AppTextThemes.primary12Bold
                                  : AppTextThemes.secondary12Medium,
                              onSelected: isSubmitting
                                  ? null
                                  : (selected) {
                                      setState(() {
                                        if (selected) {
                                          _selectedAssigneeIds.add(entry.key);
                                        } else if (_selectedAssigneeIds.length >
                                            1) {
                                          _selectedAssigneeIds
                                              .remove(entry.key);
                                        }
                                      });
                                    },
                            );
                          }).toList(),
                        ),
                      ],

                      AppSizes.heightSpace24,
                      AppButton(
                        label: _isEditing ? 'Save Changes' : 'Schedule Shoot',
                        loadingLabel:
                            _isEditing ? 'Saving...' : 'Scheduling...',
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
