import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AddTipContainer extends StatefulWidget {
  const AddTipContainer({
    super.key,
    this.amounts = const [50, 100, 200],
    this.onTipSelected,
    this.onCustomPressed,
  });

  final List<int> amounts;
  final ValueChanged<int?>? onTipSelected;
  final VoidCallback? onCustomPressed;

  @override
  State<AddTipContainer> createState() => _AddTipContainerState();
}

class _AddTipContainerState extends State<AddTipContainer> {
  int? _selectedAmount;
  var _isCustomSelected = false;

  void _selectAmount(int amount) {
    setState(() {
      _selectedAmount = amount;
      _isCustomSelected = false;
    });
    widget.onTipSelected?.call(amount);
  }

  void _selectCustom() {
    setState(() {
      _selectedAmount = null;
      _isCustomSelected = true;
    });
    widget.onCustomPressed?.call();
    widget.onTipSelected?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gray100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gray200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                AppAssets.orderDetailsMoneyIcon,
                width: 18,
                height: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'أضف إكرامية لتجذب المزيد من السائقين',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.arabicRegular14.copyWith(
                    color: AppColors.gray950,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < widget.amounts.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: TipChip(
                    label: '${widget.amounts[i]} ل.س',
                    showLeadingPlus: true,
                    isSelected: _selectedAmount == widget.amounts[i],
                    onTap: () => _selectAmount(widget.amounts[i]),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Expanded(
                child: TipChip(
                  label: 'مخصص',
                  isSelected: _isCustomSelected,
                  leadingIconAsset: AppAssets.buttonPenIcon,
                  onTap: _selectCustom,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TipChip extends StatelessWidget {
  const TipChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.leadingIconAsset,
    this.showLeadingPlus = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final String? leadingIconAsset;
  final bool showLeadingPlus;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? AppColors.primary500 : AppColors.gray950;
    final textStyle = AppTextStyles.arabicRegular12.copyWith(color: foreground);

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primary500 : AppColors.gray200,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle,
                ),
              ),
              // After the label so it sits on the visual left in RTL.
              if (showLeadingPlus) ...[
                const SizedBox(width: 2),
                Text('+', style: textStyle),
              ],
              if (leadingIconAsset != null) ...[
                const SizedBox(width: 4),
                SvgPicture.asset(
                  leadingIconAsset!,
                  width: 14,
                  height: 14,
                  colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
