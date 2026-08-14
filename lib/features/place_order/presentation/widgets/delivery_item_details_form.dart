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
import 'package:al_tayer_customer_app/features/place_order/data/models/cargo_category_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/handling_instruction_model.dart';
import 'package:al_tayer_customer_app/features/place_order/data/models/lookup_band_model.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/delivery_item_section_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';

class DeliveryItemDetailsForm extends StatefulWidget {
  const DeliveryItemDetailsForm({
    super.key,
    this.cargoCategories = const [],
    this.handlingInstructions = const [],
    this.declaredValueBands = const [],
    this.weightBands = const [],
    this.selectedCargoCategoryIds = const {},
    this.selectedHandlingInstructionIds = const {},
    this.selectedDeclaredValueBandId,
    this.selectedWeightBandId,
    this.packageCount = 1,
    this.shipmentImagePaths = const [],
    this.maxDimensionsLabel = '',
    this.onCargoCategoryToggled,
    this.onHandlingInstructionToggled,
    this.onPackageCountChanged,
    this.onDeclaredValueBandSelected,
    this.onWeightBandSelected,
    this.onImageAdded,
    this.onImageRemoved,
    this.onChooseLargerVehicle,
    this.showChooseLargerVehicle = true,
  });

  final List<CargoCategoryModel> cargoCategories;
  final List<HandlingInstructionModel> handlingInstructions;
  final List<LookupBandModel> declaredValueBands;
  final List<LookupBandModel> weightBands;
  final Set<int> selectedCargoCategoryIds;
  final Set<int> selectedHandlingInstructionIds;
  final int? selectedDeclaredValueBandId;
  final int? selectedWeightBandId;
  final int packageCount;
  final List<String> shipmentImagePaths;
  final String maxDimensionsLabel;
  final ValueChanged<int>? onCargoCategoryToggled;
  final ValueChanged<int>? onHandlingInstructionToggled;
  final ValueChanged<int>? onPackageCountChanged;
  final ValueChanged<int>? onDeclaredValueBandSelected;
  final ValueChanged<int>? onWeightBandSelected;
  final ValueChanged<String>? onImageAdded;
  final ValueChanged<int>? onImageRemoved;
  final VoidCallback? onChooseLargerVehicle;
  final bool showChooseLargerVehicle;

  @override
  State<DeliveryItemDetailsForm> createState() =>
      _DeliveryItemDetailsFormState();
}

class _DeliveryItemDetailsFormState extends State<DeliveryItemDetailsForm> {
  final _imagePickerService = ProfileImagePickerService();

  var _typesExpanded = true;
  var _valueExpanded = true;
  var _dimensionsExpanded = true;
  var _weightExpanded = true;
  var _handlingExpanded = true;
  var _isPickingImage = false;

  Future<void> _pickPhoto() async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);
    final result = await _imagePickerService.pickFromGallery();
    if (!mounted) return;
    setState(() => _isPickingImage = false);

    switch (result.status) {
      case ProfileImagePickStatus.success:
        widget.onImageAdded?.call(result.path!);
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DeliveryItemSectionCard(
          title: 'أنواع الأغراض',
          iconAsset: AppAssets.deliveryItemBoxIcon,
          isExpanded: _typesExpanded,
          onExpandedChanged: (v) => setState(() => _typesExpanded = v),
          child: Column(
            children: [
              for (final cat in widget.cargoCategories)
                _CheckboxOptionRow(
                  label: cat.name,
                  value: widget.selectedCargoCategoryIds.contains(cat.id),
                  onChanged: (_) =>
                      widget.onCargoCategoryToggled?.call(cat.id),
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
            value: widget.packageCount,
            min: 1,
            onChanged: (v) => widget.onPackageCountChanged?.call(v),
          ),
        ),
        const SizedBox(height: 10),
        DeliveryItemSectionCard(
          title: 'قيمة الأغراض',
          iconAsset: AppAssets.deliveryItemDollarIcon,
          isExpanded: _valueExpanded,
          onExpandedChanged: (v) => setState(() => _valueExpanded = v),
          child: Column(
            children: [
              for (final band in widget.declaredValueBands)
                _RadioOptionRow(
                  label: band.name,
                  value: band.id,
                  groupValue: widget.selectedDeclaredValueBandId,
                  onChanged: (id) =>
                      widget.onDeclaredValueBandSelected?.call(id),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        DeliveryItemSectionCard(
          title: 'القياس الكلي',
          iconAsset: AppAssets.deliveryItemMaximizeIcon,
          isExpanded: _dimensionsExpanded,
          onExpandedChanged: (v) => setState(() => _dimensionsExpanded = v),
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
              if (widget.maxDimensionsLabel.isNotEmpty)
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
                        widget.maxDimensionsLabel,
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
                  onPressed: widget.onChooseLargerVehicle,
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
          onExpandedChanged: (v) => setState(() => _weightExpanded = v),
          child: Column(
            children: [
              for (final band in widget.weightBands)
                _RadioOptionRow(
                  label: band.name,
                  value: band.id,
                  groupValue: widget.selectedWeightBandId,
                  onChanged: (id) => widget.onWeightBandSelected?.call(id),
                ),
            ],
          ),
        ),
        if (widget.handlingInstructions.isNotEmpty) ...[
          const SizedBox(height: 10),
          DeliveryItemSectionCard(
            title: 'تعليمات التعامل',
            iconAsset: AppAssets.deliveryItemDangerIcon,
            isExpanded: _handlingExpanded,
            onExpandedChanged: (v) => setState(() => _handlingExpanded = v),
            child: Column(
              children: [
                for (final inst in widget.handlingInstructions)
                  _CheckboxOptionRow(
                    label: inst.name,
                    value: widget.selectedHandlingInstructionIds
                        .contains(inst.id),
                    onChanged: (_) =>
                        widget.onHandlingInstructionToggled?.call(inst.id),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        DeliveryItemSectionCard(
          title: 'حمّل صورة',
          iconAsset: AppAssets.deliveryItemGalleryIcon,
          isExpandable: false,
          child: _PhotoUploadRow(
            photoPaths: widget.shipmentImagePaths,
            isPicking: _isPickingImage,
            onPick: _pickPhoto,
            onRemove: (i) => widget.onImageRemoved?.call(i),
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
  final int value;
  final int? groupValue;
  final ValueChanged<int> onChanged;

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
          AppRadioButton<int>(
            value: value,
            groupValue: groupValue ?? -1,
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
