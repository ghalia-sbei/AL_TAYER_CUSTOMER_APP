import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum AmountFieldState { initial, typing, filled, error }

/// Accepts Western + Arabic-Indic digits and normalizes to ASCII 0-9.
class _DigitsOnlyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final buffer = StringBuffer();
    for (final unit in newValue.text.runes) {
      if (unit >= 0x30 && unit <= 0x39) {
        buffer.writeCharCode(unit);
      } else if (unit >= 0x0660 && unit <= 0x0669) {
        buffer.writeCharCode(0x30 + (unit - 0x0660));
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        buffer.writeCharCode(0x30 + (unit - 0x06F0));
      }
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class AmountField extends StatefulWidget {
  const AmountField({
    super.key,
    required this.controller,
    this.focusNode,
    this.hasError = false,
    this.onChanged,
    this.currencyLabel = 'ل.س',
    this.label = 'أدخل الكمية:',
    this.placeholder = 'اضغط هنا',
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool hasError;
  final ValueChanged<String>? onChanged;
  final String currencyLabel;
  final String label;
  final String placeholder;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  late final FocusNode _focusNode;
  var _ownsFocusNode = false;

  AmountFieldState get state {
    if (widget.hasError) return AmountFieldState.error;
    if (_focusNode.hasFocus) return AmountFieldState.typing;
    if (widget.controller.text.trim().isNotEmpty) {
      return AmountFieldState.filled;
    }
    return AmountFieldState.initial;
  }

  @override
  void initState() {
    super.initState();
    _ownsFocusNode = widget.focusNode == null;
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_rebuild);
    widget.controller.addListener(_rebuild);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_rebuild);
    widget.controller.removeListener(_rebuild);
    if (_ownsFocusNode) _focusNode.dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _openKeyboard() {
    _focusNode.requestFocus();
    SystemChannels.textInput.invokeMethod('TextInput.show');
  }

  @override
  Widget build(BuildContext context) {
    final current = state;
    final isError = current == AmountFieldState.error;
    final isEmpty = widget.controller.text.trim().isEmpty;
    final showPlaceholder = isEmpty && !_focusNode.hasFocus;
    final valueColor = isError ? AppColors.error500 : AppColors.primary800;
    final underlineColor = isError ? AppColors.error500 : AppColors.gray200;
    final underlineThickness = isError ? 2.0 : 1.0;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            widget.label,
            textAlign: TextAlign.center,
            style: AppTextStyles.arabicRegular14.copyWith(
              color: AppColors.gray400,
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _openKeyboard,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (showPlaceholder) ...[
                  IgnorePointer(
                    child: SvgPicture.asset(
                      AppAssets.locationCardPenIcon,
                      width: 18,
                      height: 18,
                      fit: BoxFit.contain,
                      colorFilter: const ColorFilter.mode(
                        AppColors.gray400,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Text(
                      widget.currencyLabel,
                      style: AppTextStyles.arabicBold32.copyWith(
                        color: valueColor,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 72,
                    maxWidth: 200,
                  ),
                  child: IntrinsicWidth(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            if (showPlaceholder)
                              IgnorePointer(
                                child: Text(
                                  widget.placeholder,
                                  style: AppTextStyles.arabicBold32.copyWith(
                                    color: AppColors.gray400,
                                    height: 1,
                                  ),
                                ),
                              ),
                            TextField(
                              controller: widget.controller,
                              focusNode: _focusNode,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.ltr,
                              cursorColor: AppColors.primary500,
                              cursorWidth: 2,
                              showCursor: !showPlaceholder,
                              style: AppTextStyles.arabicBold32.copyWith(
                                color: showPlaceholder
                                    ? AppColors.transparent
                                    : valueColor,
                                height: 1,
                              ),
                              inputFormatters: [
                                _DigitsOnlyFormatter(),
                                LengthLimitingTextInputFormatter(8),
                              ],
                              decoration: const InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isCollapsed: true,
                              ),
                              onTap: _openKeyboard,
                              onChanged: widget.onChanged,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Divider(
                          height: underlineThickness,
                          thickness: underlineThickness,
                          color: underlineColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
