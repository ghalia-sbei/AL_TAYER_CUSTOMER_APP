import 'dart:io';

import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/services/profile_image_picker_service.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_checkbox.dart';
import 'package:al_tayer_customer_app/core/widgets/app_counter.dart';
import 'package:al_tayer_customer_app/core/widgets/app_radio_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/delivery_item_section_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';

class DeliveryItemDetailsForm extends StatefulWidget {
  const DeliveryItemDetailsForm({
    super.key,
    this.typesExpanded = true,
    this.valueExpanded = true,
    this.dimensionsExpanded = true,
    this.weightExpanded = true,
    this.handlingExpanded = true,
    this.showChooseLargerVehicle = true,
  });

  final bool typesExpanded;
  final bool valueExpanded;
  final bool dimensionsExpanded;
  final bool weightExpanded;
  final bool handlingExpanded;
  final bool showChooseLargerVehicle;

  @override
  State<DeliveryItemDetailsForm> createState() =>
      _DeliveryItemDetailsFormState();
}

class _DeliveryItemDetailsFormState extends State<DeliveryItemDetailsForm> {
  static const _itemTypes = [
    'الأطعمة و المشروبات',
    'الألبسة و الأكسسوارات',
    'الإلكترونيات و الأدوات',
    'الأدوات المكتبية',
    'المفروشات',
    'المواد الخام',
    'أخرى',
  ];

  static const _itemValues = [
    'أقل من 1000 ل.س',
    '1000 ل.س - 5000 ل.س',
    '5000 ل.س - 10000 ل.س',
    '10000 ل.س - 50000 ل.س',
    'أكثر من 50000 ل.س',
  ];

  static const _weights = [
    'أقل من 10 كغ',
    '10 كغ - 40 كغ',
    '40 كغ - 250 كغ',
    '250 كغ - 800 كغ',
    '800 كغ - 2000 كغ',
  ];

  static const _handlingInstructions = [
    'عنصر هش',
    'حساس لدرجة الحرارة',
    'عربة',
    'رباط ذو سقاطة (رباط تثبيت)',
    'دفعة طويلة',
    'خليج التحميل',
    'أخرى',
  ];

  final _imagePickerService = ProfileImagePickerService();
  final _selectedItemTypes = <String>{};
  final _selectedHandling = <String>{};
  final _photoPaths = <String>[];

  var _packageCount = 1;
  String? _selectedValue = 'أقل من 1000 ل.س';
  String? _selectedWeight;
  late var _typesExpanded = widget.typesExpanded;
  late var _valueExpanded = widget.valueExpanded;
  late var _dimensionsExpanded = widget.dimensionsExpanded;
  late var _weightExpanded = widget.weightExpanded;
  late var _handlingExpanded = widget.handlingExpanded;
  var _isPickingImage = false;

  Future<void> _pickPhoto() async {
    if (_isPickingImage) return;

    setState(() => _isPickingImage = true);
    final result = await _imagePickerService.pickFromGallery();
    if (!mounted) return;
    setState(() => _isPickingImage = false);

    switch (result.status) {
      case ProfileImagePickStatus.success:
        setState(() => _photoPaths.insert(0, result.path!));
      case ProfileImagePickStatus.cancelled:
        return;
      case ProfileImagePickStatus.permissionDenied:
        AppSnackbar.show(
          context,
          text: result.message!,
          type: AppSnackbarType.warning,
        );
        openAppSettings();
      case ProfileImagePickStatus.failure:
        AppSnackbar.show(
          context,
          text: result.message!,
          type: AppSnackbarType.error,
        );
    }
  }

  void _removePhoto(int index) {
    setState(() => _photoPaths.removeAt(index));
  }

  void _toggleItemType(String value) {
    setState(() {
      if (_selectedItemTypes.contains(value)) {
        _selectedItemTypes.remove(value);
      } else {
        _selectedItemTypes.add(value);
      }
    });
  }

  void _toggleHandling(String value) {
    setState(() {
      if (_selectedHandling.contains(value)) {
        _selectedHandling.remove(value);
      } else {
        _selectedHandling.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeliveryItemSectionCard(
          title: 'أنواع الأغراض',
          iconAsset: AppAssets.deliveryItemBoxIcon,
          isExpanded: _typesExpanded,
          onExpandedChanged: (value) {
            setState(() => _typesExpanded = value);
          },
          child: Column(
            children: [
              for (final type in _itemTypes)
                _CheckboxOptionRow(
                  label: type,
                  value: _selectedItemTypes.contains(type),
                  onChanged: (_) => _toggleItemType(type),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        DeliveryItemSectionCard(
          title: 'عدد الحزم',
          iconAsset: AppAssets.deliveryItemPackagesBoxIcon,
          isExpandable: false,
          trailing: AppCounter(
            value: _packageCount,
            min: 1,
            onChanged: (value) => setState(() => _packageCount = value),
          ),
        ),
        const SizedBox(height: 10),
        DeliveryItemSectionCard(
          title: 'قيمة الأغراض',
          iconAsset: AppAssets.deliveryItemDollarIcon,
          isExpanded: _valueExpanded,
          onExpandedChanged: (value) {
            setState(() => _valueExpanded = value);
          },
          child: Column(
            children: [
              for (final itemValue in _itemValues)
                _RadioOptionRow(
                  label: itemValue,
                  value: itemValue,
                  groupValue: _selectedValue,
                  onChanged: (value) {
                    setState(() => _selectedValue = value);
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        DeliveryItemSectionCard(
          title: 'القياس الكلي',
          iconAsset: AppAssets.deliveryItemMaximizeIcon,
          isExpanded: _dimensionsExpanded,
          onExpandedChanged: (value) {
            setState(() => _dimensionsExpanded = value);
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'اذا كان القياس الكلي أكبر من الحد الأقصى، يرجى اختيار مركبة أكبر.',
                textAlign: TextAlign.right,
                style: AppTextStyles.arabicRegular10.copyWith(
                  color: AppColors.gray400,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SvgPicture.asset(
                    AppAssets.deliveryItemPackagesIcon,
                    width: 12,
                    height: 12,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'الحد الأقصى للمركبة المختارة:',
                      textAlign: TextAlign.right,
                      style: AppTextStyles.arabicRegular12.copyWith(
                        color: AppColors.accent500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '0.5*0.5*0.5 متر',
                      style: AppTextStyles.arabicBold12.copyWith(
                        color: AppColors.accent500,
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.showChooseLargerVehicle) ...[
                const SizedBox(height: 16),
                AppButton(
                  text: 'اختيار مركبة أكبر',
                  type: AppButtonType.primary,
                  size: AppButtonSize.medium,
                  isExpanded: true,
                  textStyle: AppTextStyles.arabicBold16,
                  borderRadius: 8,
                  onPressed: () {},
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        DeliveryItemSectionCard(
          title: 'الوزن الكلي',
          iconAsset: AppAssets.deliveryItemWeightIcon,
          isExpanded: _weightExpanded,
          onExpandedChanged: (value) {
            setState(() => _weightExpanded = value);
          },
          child: Column(
            children: [
              for (final weight in _weights)
                _RadioOptionRow(
                  label: weight,
                  value: weight,
                  groupValue: _selectedWeight,
                  onChanged: (value) {
                    setState(() => _selectedWeight = value);
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        DeliveryItemSectionCard(
          title: 'تعليمات التعامل',
          iconAsset: AppAssets.deliveryItemDangerIcon,
          isExpanded: _handlingExpanded,
          onExpandedChanged: (value) {
            setState(() => _handlingExpanded = value);
          },
          child: Column(
            children: [
              for (final instruction in _handlingInstructions)
                _CheckboxOptionRow(
                  label: instruction,
                  value: _selectedHandling.contains(instruction),
                  onChanged: (_) => _toggleHandling(instruction),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        DeliveryItemSectionCard(
          title: 'حمّل صورة',
          iconAsset: AppAssets.deliveryItemGalleryIcon,
          isExpandable: false,
          child: _PhotoUploadRow(
            photoPaths: _photoPaths,
            isPicking: _isPickingImage,
            onPick: _pickPhoto,
            onRemove: _removePhoto,
          ),
        ),
      ],
    );
  }
}

class _CheckboxOptionRow extends StatelessWidget {
  const _CheckboxOptionRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.right,
              style:
                  (value
                          ? AppTextStyles.arabicBold10
                          : AppTextStyles.arabicRegular10)
                      .copyWith(
                        color: value ? AppColors.primary500 : AppColors.gray400,
                      ),
            ),
          ),
          AppCheckbox(value: value, onChanged: onChanged, hitExtent: 30),
        ],
      ),
    );
  }
}

class _RadioOptionRow extends StatelessWidget {
  const _RadioOptionRow({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  final String label;
  final String value;
  final String? groupValue;
  final ValueChanged<String> onChanged;

  bool get _isSelected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.right,
              style:
                  (_isSelected
                          ? AppTextStyles.arabicBold10
                          : AppTextStyles.arabicRegular10)
                      .copyWith(
                        color: _isSelected
                            ? AppColors.primary500
                            : AppColors.gray400,
                      ),
            ),
          ),
          AppRadioButton<String>(
            value: value,
            groupValue: groupValue ?? '',
            onChanged: onChanged,
            hitExtent: 30,
          ),
        ],
      ),
    );
  }
}

class _PhotoUploadRow extends StatelessWidget {
  const _PhotoUploadRow({
    required this.photoPaths,
    required this.isPicking,
    required this.onPick,
    required this.onRemove,
  });

  final List<String> photoPaths;
  final bool isPicking;
  final VoidCallback onPick;
  final ValueChanged<int> onRemove;

  static const double _tileSize = 100;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < photoPaths.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            _UploadedPhotoTile(
              path: photoPaths[i],
              size: _tileSize,
              onRemove: () => onRemove(i),
            ),
          ],
          if (photoPaths.isNotEmpty) const SizedBox(width: 10),
          _UploadPhotoTile(
            size: _tileSize,
            isPicking: isPicking,
            onTap: onPick,
          ),
        ],
      ),
    );
  }
}

class _UploadPhotoTile extends StatelessWidget {
  const _UploadPhotoTile({
    required this.size,
    required this.isPicking,
    required this.onTap,
  });

  final double size;
  final bool isPicking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: isPicking ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.gray100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.gray200),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isPicking)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                SvgPicture.asset(
                  AppAssets.imagePickerIcon,
                  width: 24,
                  height: 24,
                  colorFilter: const ColorFilter.mode(
                    AppColors.gray400,
                    BlendMode.srcIn,
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'اختر صورة',
                style: AppTextStyles.arabicRegular10.copyWith(
                  color: AppColors.gray400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadedPhotoTile extends StatelessWidget {
  const _UploadedPhotoTile({
    required this.path,
    required this.size,
    required this.onRemove,
  });

  final String path;
  final double size;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.accent500),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.file(
              File(path),
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 4,
          left: 4,
          child: Material(
            color: AppColors.white.withValues(alpha: 0.9),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: AppColors.gray700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
