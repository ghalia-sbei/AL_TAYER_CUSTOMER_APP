import 'dart:async';

import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum TimeSheetMode { now, scheduled }

class TimeSheetResult {
  const TimeSheetResult.now() : mode = TimeSheetMode.now, scheduledAt = null;

  const TimeSheetResult.scheduled(this.scheduledAt)
    : mode = TimeSheetMode.scheduled;

  final TimeSheetMode mode;
  final DateTime? scheduledAt;

  bool get isNow => mode == TimeSheetMode.now;
}

class TimeSheet extends StatefulWidget {
  const TimeSheet({super.key});

  static Future<TimeSheetResult?> show(BuildContext context) {
    return showModalBottomSheet<TimeSheetResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => const TimeSheet(),
    );
  }

  @override
  State<TimeSheet> createState() => _TimeSheetState();
}

class _TimeSheetState extends State<TimeSheet> {
  static const _dayCount = 14;
  static const _arabicMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  static const _arabicWeekdays = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  var _mode = TimeSheetMode.now;
  late final List<DateTime> _dates;
  late DateTime _selectedDate;
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;
  var _hour = 10;
  var _minute = 32;
  var _isAm = true;
  String? _snackbarText;
  Timer? _snackbarTimer;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _dates = List.generate(
      _dayCount,
      (index) => today.add(Duration(days: index)),
    );
    _selectedDate = _dates.first;

    final currentHour24 = now.hour;
    _isAm = currentHour24 < 12;
    _hour = currentHour24 % 12;
    if (_hour == 0) {
      _hour = 12;
    }
    _minute = now.minute;

    _hourController = FixedExtentScrollController(initialItem: _hour - 1);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
  }

  @override
  void dispose() {
    _snackbarTimer?.cancel();
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _showSheetSnackbar(String text) {
    _snackbarTimer?.cancel();
    setState(() => _snackbarText = text);
    _snackbarTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      setState(() => _snackbarText = null);
    });
  }

  DateTime _buildScheduledDateTime() {
    var hour24 = _hour % 12;
    if (!_isAm) {
      hour24 += 12;
    }
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      hour24,
      _minute,
    );
  }

  void _confirm() {
    if (_mode == TimeSheetMode.now) {
      Navigator.of(context).pop(const TimeSheetResult.now());
      return;
    }

    final scheduledAt = _buildScheduledDateTime();
    final now = DateTime.now();
    final minAllowed = now.add(const Duration(minutes: 30));
    final maxAllowed = now.add(const Duration(days: 30));

    if (scheduledAt.isBefore(minAllowed)) {
      _showSheetSnackbar(
        'يجب جدولة الطلب قبل 30 دقيقة على الأقل من الوقت الحالي',
      );
      return;
    }
    if (scheduledAt.isAfter(maxAllowed)) {
      _showSheetSnackbar('لا يمكن جدولة الطلب لأكثر من 30 يوماً مقدماً');
      return;
    }

    Navigator.of(context).pop(TimeSheetResult.scheduled(scheduledAt));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_snackbarText != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Material(
              color: AppColors.transparent,
              child: AppSnackbar(
                text: _snackbarText!,
                type: AppSnackbarType.warning,
                onDismiss: () {
                  _snackbarTimer?.cancel();
                  setState(() => _snackbarText = null);
                },
              ),
            ),
          ),
        Material(
          color: AppColors.gray100,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          clipBehavior: Clip.antiAlias,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'وقت التعبئة',
                      style: AppTextStyles.arabicBold22.copyWith(
                        color: AppColors.gray950,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _ModeToggle(
                      mode: _mode,
                      onChanged: (mode) => setState(() => _mode = mode),
                    ),
                    if (_mode == TimeSheetMode.scheduled) ...[
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 104,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _dates.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final date = _dates[index];
                            final isSelected =
                                date.year == _selectedDate.year &&
                                date.month == _selectedDate.month &&
                                date.day == _selectedDate.day;
                            return _DateCard(
                              month: _arabicMonths[date.month - 1],
                              day: date.day.toString(),
                              weekday: _arabicWeekdays[date.weekday - 1],
                              isSelected: isSelected,
                              onTap: () => setState(() => _selectedDate = date),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      _TimePickerRow(
                        hourController: _hourController,
                        minuteController: _minuteController,
                        hour: _hour,
                        minute: _minute,
                        isAm: _isAm,
                        onHourChanged: (value) => setState(() => _hour = value),
                        onMinuteChanged: (value) =>
                            setState(() => _minute = value),
                        onAmPmChanged: (isAm) => setState(() => _isAm = isAm),
                      ),
                    ],
                    const SizedBox(height: 24),
                    AppButton(
                      text: 'تأكيد',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: _confirm,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.mode, required this.onChanged});

  final TimeSheetMode mode;
  final ValueChanged<TimeSheetMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeChip(
              label: 'الآن',
              iconAsset: AppAssets.timeSheetClockIcon,
              isSelected: mode == TimeSheetMode.now,
              onTap: () => onChanged(TimeSheetMode.now),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModeChip(
              label: 'مجدول',
              iconAsset: AppAssets.timeSheetCalendarIcon,
              isSelected: mode == TimeSheetMode.scheduled,
              onTap: () => onChanged(TimeSheetMode.scheduled),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.iconAsset,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? AppColors.white : AppColors.primary500;

    return Material(
      color: isSelected ? AppColors.primary500 : AppColors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                iconAsset,
                width: 16,
                height: 16,
                colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.arabicRegular16.copyWith(
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({
    required this.month,
    required this.day,
    required this.weekday,
    required this.isSelected,
    required this.onTap,
  });

  final String month;
  final String day;
  final String weekday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? AppColors.white : AppColors.primary500;

    return Material(
      color: isSelected ? AppColors.primary500 : AppColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 66,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: isSelected ? null : Border.all(color: AppColors.primary500),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  month,
                  maxLines: 1,
                  style: AppTextStyles.arabicRegular14.copyWith(
                    color: foreground,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                day,
                style: AppTextStyles.arabicBold20.copyWith(color: foreground),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  weekday,
                  maxLines: 1,
                  style: AppTextStyles.arabicRegular12.copyWith(
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimePickerRow extends StatelessWidget {
  const _TimePickerRow({
    required this.hourController,
    required this.minuteController,
    required this.hour,
    required this.minute,
    required this.isAm,
    required this.onHourChanged,
    required this.onMinuteChanged,
    required this.onAmPmChanged,
  });

  final FixedExtentScrollController hourController;
  final FixedExtentScrollController minuteController;
  final int hour;
  final int minute;
  final bool isAm;
  final ValueChanged<int> onHourChanged;
  final ValueChanged<int> onMinuteChanged;
  final ValueChanged<bool> onAmPmChanged;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: [
          Expanded(
            child: _WheelPicker(
              controller: hourController,
              itemCount: 12,
              selectedIndex: hour - 1,
              labelBuilder: (index) => '${index + 1} h',
              onSelectedItemChanged: (index) => onHourChanged(index + 1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              ':',
              style: AppTextStyles.arabicBold20.copyWith(
                color: AppColors.primary500,
              ),
            ),
          ),
          Expanded(
            child: _WheelPicker(
              controller: minuteController,
              itemCount: 60,
              selectedIndex: minute,
              labelBuilder: (index) => '${index.toString().padLeft(2, '0')} m',
              onSelectedItemChanged: onMinuteChanged,
            ),
          ),
          const SizedBox(width: 20),
          _AmPmToggle(isAm: isAm, onChanged: onAmPmChanged),
        ],
      ),
    );
  }
}

class _WheelPicker extends StatelessWidget {
  const _WheelPicker({
    required this.controller,
    required this.itemCount,
    required this.selectedIndex,
    required this.labelBuilder,
    required this.onSelectedItemChanged,
  });

  final FixedExtentScrollController controller;
  final int itemCount;
  final int selectedIndex;
  final String Function(int index) labelBuilder;
  final ValueChanged<int> onSelectedItemChanged;

  static const double _itemExtent = 32;

  Future<void> _animateTo(int index) async {
    if (!controller.hasClients) {
      return;
    }
    await controller.animateToItem(
      index.clamp(0, itemCount - 1),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _itemExtent * 3,
      padding: const EdgeInsetsDirectional.only(start: 4, end: 4),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 30,
                  margin: const EdgeInsets.symmetric(horizontal: 22),
                  decoration: BoxDecoration(
                    color: AppColors.primary500,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                ListWheelScrollView.useDelegate(
                  controller: controller,
                  itemExtent: _itemExtent,
                  physics: const FixedExtentScrollPhysics(),
                  perspective: 0.003,
                  diameterRatio: 2.0,
                  onSelectedItemChanged: onSelectedItemChanged,
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: itemCount,
                    builder: (context, index) {
                      final isSelected = index == selectedIndex;
                      return Center(
                        child: Text(
                          labelBuilder(index),
                          style:
                              (isSelected
                                      ? AppTextStyles.arabicBold16
                                      : AppTextStyles.arabicRegular12)
                                  .copyWith(
                                    color: isSelected
                                        ? AppColors.primary50
                                        : AppColors.gray400,
                                  ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 2),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _WheelArrowButton(
                asset: AppAssets.timeSheetArrowUpIcon,
                onPressed: () => _animateTo(selectedIndex - 1),
              ),
              _WheelArrowButton(
                asset: AppAssets.timeSheetArrowDownIcon,
                onPressed: () => _animateTo(selectedIndex + 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WheelArrowButton extends StatelessWidget {
  const _WheelArrowButton({required this.asset, required this.onPressed});

  final String asset;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: SvgPicture.asset(asset, width: 20, height: 20),
      ),
    );
  }
}

class _AmPmToggle extends StatelessWidget {
  const _AmPmToggle({required this.isAm, required this.onChanged});

  final bool isAm;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _AmPmIconButton(
            asset: isAm
                ? AppAssets.timeSheetSunSelectedIcon
                : AppAssets.timeSheetSunIcon,
            isSelected: isAm,
            onTap: () => onChanged(true),
          ),
          const SizedBox(height: 4),
          _AmPmIconButton(
            asset: !isAm
                ? AppAssets.timeSheetMoonSelectedIcon
                : AppAssets.timeSheetMoonIcon,
            isSelected: !isAm,
            onTap: () => onChanged(false),
          ),
        ],
      ),
    );
  }
}

class _AmPmIconButton extends StatelessWidget {
  const _AmPmIconButton({
    required this.asset,
    required this.isSelected,
    required this.onTap,
  });

  final String asset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primary500 : AppColors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(child: SvgPicture.asset(asset, width: 22, height: 22)),
        ),
      ),
    );
  }
}
