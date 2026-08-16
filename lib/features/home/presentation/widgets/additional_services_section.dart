import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_checkbox.dart';
import 'package:flutter/material.dart';

class VehicleServiceRadioOption {
  const VehicleServiceRadioOption({
    required this.id,
    required this.label,
    required this.priceLabel,
  });

  final String id;
  final String label;
  final String priceLabel;
}

enum VehicleServiceType { checkbox, expandableRadios }

class VehicleAdditionalService {
  const VehicleAdditionalService.checkbox({
    required this.id,
    required this.title,
    required this.trailingLabel,
  }) : type = VehicleServiceType.checkbox,
       options = const [];

  const VehicleAdditionalService.expandableRadios({
    required this.id,
    required this.title,
    required this.options,
  }) : type = VehicleServiceType.expandableRadios,
       trailingLabel = null;

  final String id;
  final String title;
  final VehicleServiceType type;
  final String? trailingLabel;
  final List<VehicleServiceRadioOption> options;
}

typedef ServiceToggleCallback = void Function(String serviceId, int quantity);

class AdditionalServicesSection extends StatefulWidget {
  const AdditionalServicesSection({
    super.key,
    required this.services,
    this.onServiceToggled,
    this.initialQuantities = const {},
  });

  final List<VehicleAdditionalService> services;
  final ServiceToggleCallback? onServiceToggled;

  /// serviceId (string) → quantity. Applied once when the section mounts.
  final Map<String, int> initialQuantities;

  @override
  State<AdditionalServicesSection> createState() =>
      _AdditionalServicesSectionState();
}

class _AdditionalServicesSectionState extends State<AdditionalServicesSection> {
  final Set<String> _checkedServiceIds = {};
  final Set<String> _expandedServiceIds = {};
  final Map<String, String> _selectedOptionIds = {};

  @override
  void initState() {
    super.initState();
    _applyInitialQuantities();
  }

  void _applyInitialQuantities() {
    for (final entry in widget.initialQuantities.entries) {
      final serviceId = entry.key;
      final quantity = entry.value;
      if (quantity <= 0) continue;

      VehicleAdditionalService? service;
      for (final s in widget.services) {
        if (s.id == serviceId) {
          service = s;
          break;
        }
      }
      if (service == null) continue;

      _checkedServiceIds.add(serviceId);
      if (service.type == VehicleServiceType.expandableRadios) {
        final optionId = '${serviceId}_$quantity';
        final hasOption = service.options.any((o) => o.id == optionId);
        if (hasOption) {
          _selectedOptionIds[serviceId] = optionId;
          _expandedServiceIds.add(serviceId);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.services.isEmpty) {
      return const SizedBox.shrink();
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'الخدمات الإضافية',
            textAlign: TextAlign.right,
            style: AppTextStyles.arabicRegular12.copyWith(
              color: AppColors.primary500,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < widget.services.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _buildServiceCard(widget.services[i]),
          ],
        ],
      ),
    );
  }

  Widget _buildServiceCard(VehicleAdditionalService service) {
    return switch (service.type) {
      VehicleServiceType.checkbox => _CheckboxServiceCard(
        service: service,
        isChecked: _checkedServiceIds.contains(service.id),
        onChanged: (checked) {
          setState(() {
            if (checked) {
              _checkedServiceIds.add(service.id);
            } else {
              _checkedServiceIds.remove(service.id);
            }
          });
          widget.onServiceToggled?.call(service.id, checked ? 1 : 0);
        },
      ),
      VehicleServiceType.expandableRadios => _ExpandableRadiosServiceCard(
        service: service,
        isExpanded: _expandedServiceIds.contains(service.id),
        selectedOptionId: _selectedOptionIds[service.id],
        onHeaderTap: () {
          setState(() {
            if (_expandedServiceIds.contains(service.id)) {
              _expandedServiceIds.remove(service.id);
            } else {
              _expandedServiceIds.add(service.id);
            }
          });
        },
        onCleared: () {
          setState(() {
            _checkedServiceIds.remove(service.id);
            _selectedOptionIds.remove(service.id);
          });
          widget.onServiceToggled?.call(service.id, 0);
        },
        onOptionSelected: (optionId) {
          setState(() {
            _selectedOptionIds[service.id] = optionId;
            _checkedServiceIds.add(service.id);
            _expandedServiceIds.add(service.id);
          });
          final parts = optionId.split('_');
          final quantity = parts.length > 1 ? int.tryParse(parts.last) ?? 1 : 1;
          widget.onServiceToggled?.call(service.id, quantity);
        },
      ),
    };
  }
}

class _CheckboxServiceCard extends StatelessWidget {
  const _CheckboxServiceCard({
    required this.service,
    required this.isChecked,
    required this.onChanged,
  });

  final VehicleAdditionalService service;
  final bool isChecked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          AppCheckbox(value: isChecked, onChanged: onChanged, size: 16),
          Expanded(
            child: Text(
              service.title,
              textAlign: TextAlign.right,
              style: AppTextStyles.arabicRegular12.copyWith(
                color: AppColors.gray500,
              ),
            ),
          ),
          Text(
            service.trailingLabel ?? '',
            style: AppTextStyles.arabicBold12.copyWith(
              color: AppColors.primary500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandableRadiosServiceCard extends StatelessWidget {
  const _ExpandableRadiosServiceCard({
    required this.service,
    required this.isExpanded,
    required this.selectedOptionId,
    required this.onHeaderTap,
    required this.onCleared,
    required this.onOptionSelected,
  });

  final VehicleAdditionalService service;
  final bool isExpanded;
  final String? selectedOptionId;
  final VoidCallback onHeaderTap;
  final VoidCallback onCleared;
  final ValueChanged<String> onOptionSelected;

  bool get _hasSelection => selectedOptionId != null;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _hasSelection ? AppColors.primary500 : AppColors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onHeaderTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  if (_hasSelection)
                    AppCheckbox(
                      value: true,
                      onChanged: (_) => onCleared(),
                      size: 18,
                    ),
                  Expanded(
                    child: Text(
                      service.title,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.arabicBold12.copyWith(
                        color: _hasSelection
                            ? AppColors.primary500
                            : AppColors.gray500,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.gray400,
                    size: 22,
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
              child: Column(
                children: [
                  for (final option in service.options)
                    _RadioOptionRow(
                      option: option,
                      groupValue: selectedOptionId,
                      onChanged: onOptionSelected,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RadioOptionRow extends StatelessWidget {
  const _RadioOptionRow({
    required this.option,
    required this.groupValue,
    required this.onChanged,
  });

  final VehicleServiceRadioOption option;
  final String? groupValue;
  final ValueChanged<String> onChanged;

  bool get _isSelected => option.id == groupValue;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(option.id),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _isSelected ? AppColors.primary500 : AppColors.gray300,
                  width: 1.5,
                ),
              ),
              child: _isSelected
                  ? const DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.primary500,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                option.label,
                textAlign: TextAlign.right,
                style: AppTextStyles.arabicRegular10.copyWith(
                  color: AppColors.gray500,
                ),
              ),
            ),
            Text(
              option.priceLabel,
              style: AppTextStyles.arabicBold10.copyWith(
                color: AppColors.primary500,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
