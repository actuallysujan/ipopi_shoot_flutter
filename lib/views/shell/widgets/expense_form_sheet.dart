import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_field.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/bloc/calendar/calendar_bloc.dart';
import '../../../data/bloc/expense/expense_bloc.dart';
import '../../../data/bloc/expense/expense_event.dart';
import '../../../data/bloc/expense/expense_state.dart';
import '../../../data/models/calendar_event_model.dart';
import '../../../data/models/expense_model.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';

/// Modal bottom sheet for submitting a new production expense with complete bill
/// photograph(s) (`POST /api/v1/expenses`) or editing/resubmitting a pending or
/// rejected expense (`PATCH /api/v1/expenses/:id`).
class ExpenseFormSheet extends StatefulWidget {
  final ExpenseModel? existingExpense;
  final UserModel currentUser;
  final List<CalendarEventModel> availableShoots;

  const ExpenseFormSheet({
    super.key,
    this.existingExpense,
    required this.currentUser,
    required this.availableShoots,
  });

  static Future<void> show(
    BuildContext context, {
    ExpenseModel? existingExpense,
    required UserModel currentUser,
  }) async {
    final expenseBloc = context.read<ExpenseBloc>();
    final shoots = context.read<CalendarBloc>().state.events;

    final successMessage = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<ExpenseBloc>.value(
        value: expenseBloc,
        child: ExpenseFormSheet(
          existingExpense: existingExpense,
          currentUser: currentUser,
          availableShoots: shoots,
        ),
      ),
    );

    if (successMessage != null && successMessage.isNotEmpty) {
      AppSnackbar.success(successMessage);
    }
  }

  @override
  State<ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<ExpenseFormSheet> {
  static const String _noShootKey = '__no_shoot__';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _descriptionCtrl;
  late final TextEditingController _dateDisplayCtrl;

  late String _category;
  late String _designation;
  late DateTime _expenseDate;
  late String _selectedShootId;

  final List<PickedBillFile> _pickedBills = [];
  bool _replaceExistingBills = false;
  bool _hasSubmitted = false;

  bool get _isEditing => widget.existingExpense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existingExpense;

    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _amountCtrl = TextEditingController(
      text: e != null ? e.amount.toString() : '',
    );
    _descriptionCtrl = TextEditingController(text: e?.description ?? '');

    _category = e?.category ?? ExpenseConstants.catTravel;
    _designation = AppDesignations.all.contains(
      e?.userDesignation ?? widget.currentUser.designation,
    )
        ? (e?.userDesignation ?? widget.currentUser.designation)
        : AppDesignations.other;
    _expenseDate = e?.expenseDate ?? DateTime.now();

    final existingShootId = e?.shootEventId;
    final hasShootInList = existingShootId != null &&
        widget.availableShoots.any((s) => s.id == existingShootId);
    _selectedShootId = hasShootInList ? existingShootId : _noShootKey;

    _dateDisplayCtrl = TextEditingController(
      text: AppDateFormatter.formatDateTime(_expenseDate),
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _descriptionCtrl.dispose();
    _dateDisplayCtrl.dispose();
    super.dispose();
  }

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
    if (lower.endsWith('.pdf')) return 'application/pdf';
    return 'image/jpeg';
  }

  int get _remainingBillSlots {
    final existingCount = (!_isEditing || _replaceExistingBills)
        ? 0
        : (widget.existingExpense?.bills.length ?? 0);
    final used = existingCount + _pickedBills.length;
    return (ExpenseConstants.maxBillsPerExpense - used)
        .clamp(0, ExpenseConstants.maxBillsPerExpense);
  }

  Future<void> _pickFromCamera() async {
    if (_remainingBillSlots <= 0) {
      AppSnackbar.info(
        'Maximum ${ExpenseConstants.maxBillsPerExpense} bill photos allowed per expense.',
      );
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
      if (!mounted) return;
      setState(() {
        _pickedBills.add(
          PickedBillFile(
            fileName:
                photo.name.isNotEmpty ? photo.name : 'bill_${DateTime.now().millisecondsSinceEpoch}.jpg',
            mimeType: _inferMimeType(photo),
            bytes: bytes,
          ),
        );
      });
    } catch (e) {
      AppSnackbar.error('Unable to open camera: $e');
    }
  }

  Future<void> _pickFromGallery() async {
    final slots = _remainingBillSlots;
    if (slots <= 0) {
      AppSnackbar.info(
        'Maximum ${ExpenseConstants.maxBillsPerExpense} bill photos allowed per expense.',
      );
      return;
    }
    try {
      final photos = await _picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 2200,
      );
      if (photos.isEmpty) return;

      final selected = photos.take(slots);
      final loaded = <PickedBillFile>[];
      for (final file in selected) {
        final bytes = await file.readAsBytes();
        loaded.add(
          PickedBillFile(
            fileName: file.name.isNotEmpty
                ? file.name
                : 'bill_${DateTime.now().millisecondsSinceEpoch}.jpg',
            mimeType: _inferMimeType(file),
            bytes: bytes,
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        _pickedBills.addAll(loaded);
      });
    } catch (e) {
      AppSnackbar.error('Unable to select bill photos: $e');
    }
  }

  Future<void> _pickExpenseDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _expenseDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_expenseDate),
    );
    if (pickedTime == null || !mounted) return;

    setState(() {
      _expenseDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      _dateDisplayCtrl.text = AppDateFormatter.formatDateTime(_expenseDate);
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final parsedAmount = double.tryParse(_amountCtrl.text.trim());
    if (parsedAmount == null || parsedAmount <= 0) {
      AppSnackbar.error('Please enter a valid expense amount greater than 0.');
      return;
    }

    if (!_isEditing && _pickedBills.isEmpty) {
      AppSnackbar.error(
        'Please attach at least one complete bill photograph.',
      );
      return;
    }

    if (_isEditing && _replaceExistingBills && _pickedBills.isEmpty) {
      AppSnackbar.error(
        'Attach at least one new bill photograph when replacing existing bills.',
      );
      return;
    }

    _hasSubmitted = true;
    final resolvedShootId =
        _selectedShootId == _noShootKey ? null : _selectedShootId;
    final bloc = context.read<ExpenseBloc>();

    if (_isEditing) {
      bloc.add(
        ExpenseUpdateRequested(
          expenseId: widget.existingExpense!.id,
          title: _titleCtrl.text,
          description: _descriptionCtrl.text,
          category: _category,
          amount: parsedAmount,
          expenseDate: _expenseDate,
          shootEventId: resolvedShootId,
          newBills: _pickedBills.isEmpty ? null : List.of(_pickedBills),
          replaceBills: _replaceExistingBills,
        ),
      );
    } else {
      bloc.add(
        ExpenseCreateRequested(
          title: _titleCtrl.text,
          description: _descriptionCtrl.text,
          category: _category,
          amount: parsedAmount,
          expenseDate: _expenseDate,
          shootEventId: resolvedShootId,
          designation: _designation,
          bills: List.of(_pickedBills),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final shootMap = <String, String>{
      _noShootKey: 'General / Not linked to a specific shoot',
      for (final shoot in widget.availableShoots)
        shoot.id: shoot.title,
    };

    return BlocConsumer<ExpenseBloc, ExpenseState>(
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
        final wasRejected = widget.existingExpense?.isRejected == true;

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
                            _isEditing
                                ? (wasRejected
                                    ? 'Edit & Resubmit Expense'
                                    : 'Edit Expense')
                                : 'Submit Expense Bill',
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

                      if (wasRejected) ...[
                        AppSizes.heightSpace8,
                        Container(
                          padding: AppPadding.all(AppSizes.size12),
                          decoration: BoxDecoration(
                            color: AppColors.warningLight,
                            borderRadius:
                                BorderRadius.circular(AppSizes.borderRadiusMd),
                            border: Border.all(color: AppColors.warning),
                          ),
                          child: const Text(
                            'Saving updates will automatically resubmit this expense to HR as Pending.',
                            style: AppTextThemes.primary12Medium,
                          ),
                        ),
                      ],
                      AppSizes.heightSpace16,

                      // 1. Bill Photographs Picker
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Bill Photographs *',
                            style: AppTextThemes.primary13Medium,
                          ),
                          Text(
                            'Up to ${ExpenseConstants.maxBillsPerExpense} photos',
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
                              label: 'Take Photo',
                              onPressed: isSubmitting ? null : _pickFromCamera,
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
                              label: 'Choose Bills',
                              onPressed: isSubmitting ? null : _pickFromGallery,
                            ),
                          ),
                        ],
                      ),

                      if (_pickedBills.isNotEmpty) ...[
                        AppSizes.heightSpace12,
                        SizedBox(
                          height: 86,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _pickedBills.length,
                            separatorBuilder: (_, _) => AppSizes.widthSpace10,
                            itemBuilder: (context, index) {
                              final bill = _pickedBills[index];
                              return Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.borderRadiusMd,
                                    ),
                                    child: Container(
                                      width: 82,
                                      height: 82,
                                      decoration: BoxDecoration(
                                        color: AppColors.fieldFill,
                                        border:
                                            Border.all(color: AppColors.border),
                                      ),
                                      child: bill.isImage
                                          ? Image.memory(
                                              bill.bytes,
                                              fit: BoxFit.cover,
                                            )
                                          : const Icon(
                                              Icons.picture_as_pdf_outlined,
                                              color: AppColors.textPrimary,
                                            ),
                                    ),
                                  ),
                                  Positioned(
                                    top: -4,
                                    right: -4,
                                    child: GestureDetector(
                                      onTap: isSubmitting
                                          ? null
                                          : () {
                                              setState(() {
                                                _pickedBills.removeAt(index);
                                              });
                                            },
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

                      if (_isEditing &&
                          (widget.existingExpense?.bills.isNotEmpty ??
                              false)) ...[
                        AppSizes.heightSpace10,
                        GestureDetector(
                          onTap: isSubmitting
                              ? null
                              : () {
                                  setState(() {
                                    _replaceExistingBills =
                                        !_replaceExistingBills;
                                  });
                                },
                          child: Row(
                            children: [
                              SizedBox(
                                width: AppSizes.size20,
                                height: AppSizes.size20,
                                child: Checkbox(
                                  value: _replaceExistingBills,
                                  activeColor: AppColors.primaryYellow,
                                  checkColor: AppColors.textPrimary,
                                  onChanged: isSubmitting
                                      ? null
                                      : (val) {
                                          setState(() {
                                            _replaceExistingBills =
                                                val ?? false;
                                          });
                                        },
                                ),
                              ),
                              AppSizes.widthSpace8,
                              Expanded(
                                child: Text(
                                  'Replace existing ${widget.existingExpense!.bills.length} bill photo(s)',
                                  style: AppTextThemes.secondary12Medium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      AppSizes.heightSpace16,

                      // 2. Title & Amount
                      AppTextField(
                        label: 'Expense Title',
                        hintText: 'e.g. Cab to Mysore Studio / Crew Lunch',
                        controller: _titleCtrl,
                        isRequired: true,
                        enabled: !isSubmitting,
                        prefixIcon: const Icon(
                          Icons.receipt_long_outlined,
                          color: AppColors.textSecondary,
                          size: AppSizes.size20,
                        ),
                      ),
                      AppSizes.heightSpace14,

                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Amount (INR)',
                              hintText: 'e.g. 1450',
                              controller: _amountCtrl,
                              fieldType: AppFieldType.decimal,
                              isRequired: true,
                              enabled: !isSubmitting,
                              prefixIcon: const Icon(
                                Icons.currency_rupee_rounded,
                                color: AppColors.textSecondary,
                                size: AppSizes.size18,
                              ),
                            ),
                          ),
                          AppSizes.widthSpace12,
                          Expanded(
                            child: AppDropdown<String>(
                              label: 'Category',
                              hintText: 'Category',
                              value: _category,
                              enabled: !isSubmitting,
                              items: ExpenseConstants.categories,
                              itemLabelBuilder: ExpenseConstants.categoryLabel,
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _category = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      AppSizes.heightSpace14,

                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Bill Date & Time',
                              hintText: 'Select date & time',
                              controller: _dateDisplayCtrl,
                              fieldType: AppFieldType.date,
                              isRequired: true,
                              enabled: !isSubmitting,
                              onTap: _pickExpenseDateTime,
                              prefixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                color: AppColors.textSecondary,
                                size: AppSizes.size18,
                              ),
                            ),
                          ),
                          if (!_isEditing) ...[
                            AppSizes.widthSpace12,
                            Expanded(
                              child: AppDropdown<String>(
                                label: 'Your Role / Craft',
                                hintText: 'Designation',
                                value: _designation,
                                enabled: !isSubmitting,
                                items: AppDesignations.all,
                                itemLabelBuilder: AppDesignations.label,
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _designation = val);
                                  }
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                      AppSizes.heightSpace14,

                      // 3. Optional Linked Shoot
                      AppDropdown<String>(
                        label: 'Linked Shoot (Optional)',
                        hintText: 'Select shoot event',
                        value: _selectedShootId,
                        enabled: !isSubmitting,
                        items: shootMap.keys.toList(),
                        itemLabelBuilder: (id) => shootMap[id] ?? id,
                        prefixIcon: const Icon(
                          Icons.videocam_outlined,
                          color: AppColors.textSecondary,
                          size: AppSizes.size18,
                        ),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedShootId = val);
                          }
                        },
                      ),
                      AppSizes.heightSpace14,

                      AppTextField(
                        label: 'Notes / Vendor Details',
                        hintText: 'Vendor name, purpose, or reimbursement notes...',
                        controller: _descriptionCtrl,
                        fieldType: AppFieldType.multiline,
                        maxLines: 2,
                        enabled: !isSubmitting,
                      ),

                      AppSizes.heightSpace24,
                      AppButton(
                        label: _isEditing
                            ? (wasRejected
                                ? 'Update & Resubmit to HR'
                                : 'Save Expense')
                            : 'Submit Expense to HR',
                        loadingLabel: 'Uploading Bills...',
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
