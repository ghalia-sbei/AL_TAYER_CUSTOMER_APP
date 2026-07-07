import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppPhoneTextField extends StatefulWidget {
  const AppPhoneTextField({
    super.key,
    this.state,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.showLabel = true,
    this.showSupportingText = true,
    this.countryCode = '+963',
    this.countryFlag,
    this.label = 'Label',
    this.hintText = 'رقم الهاتف',
    this.supportingText,
    this.maxLength = 10,
  });

  /// Use for preview/testing. When null, state is derived from focus and text.
  final AppTextFieldState? state;

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  final bool showLabel;
  final bool showSupportingText;
  final String countryCode;
  final Widget? countryFlag;

  final String label;
  final String hintText;
  final String? supportingText;
  final int maxLength;

  static const double _totalWidth = 350;
  static const double _codeWidth = 87;
  static const double _phoneWidth = 245;
  static const double _height = 48;
  static const double _radius = 12;
  static const double _borderWidth = 1;
  static const double _gap = 4;
  static const double _paddingVertical = 8;
  static const double _paddingHorizontal = 12;

  @override
  State<AppPhoneTextField> createState() => _AppPhoneTextFieldState();
}

class _AppPhoneTextFieldState extends State<AppPhoneTextField> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  var _ownsController = false;
  var _ownsFocusNode = false;

  @override
  void initState() {
    super.initState();
    _initController();
    _initFocusNode();
    _controller.addListener(_handleStateChange);
    _focusNode.addListener(_handleStateChange);
  }

  void _initController() {
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
  }

  void _initFocusNode() {
    _ownsFocusNode = widget.focusNode == null;
    _focusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void didUpdateWidget(covariant AppPhoneTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_handleStateChange);
      if (_ownsController) {
        _controller.dispose();
      }
      _initController();
      _controller.addListener(_handleStateChange);
    }

    if (oldWidget.focusNode != widget.focusNode) {
      _focusNode.removeListener(_handleStateChange);
      if (_ownsFocusNode) {
        _focusNode.dispose();
      }
      _initFocusNode();
      _focusNode.addListener(_handleStateChange);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleStateChange);
    _focusNode.removeListener(_handleStateChange);
    if (_ownsController) {
      _controller.dispose();
    }
    if (_ownsFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _handleStateChange() {
    if (widget.state == null) {
      setState(() {});
    }
  }

  AppTextFieldState get _resolvedState {
    if (widget.state != null) {
      return widget.state!;
    }

    if (!widget.enabled) {
      return AppTextFieldState.disabled;
    }

    if (_focusNode.hasFocus) {
      return AppTextFieldState.focused;
    }

    if (_controller.text.isNotEmpty) {
      return AppTextFieldState.filled;
    }

    return AppTextFieldState.enabled;
  }

  _PhoneFieldColors get _phoneColors => _phoneFieldColorsFor(_resolvedState);

  _CountryCodeColors get _codeColors => _countryCodeColorsFor(_resolvedState);

  String get _supportingText {
    if (widget.supportingText != null) {
      return widget.supportingText!;
    }
    return '${_controller.text.length}/${widget.maxLength}';
  }

  @override
  Widget build(BuildContext context) {
    final phoneColors = _phoneColors;
    final codeColors = _codeColors;
    final isDisabled = _resolvedState == AppTextFieldState.disabled;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(
        width: AppPhoneTextField._totalWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showLabel) ...[
              Text(
                widget.label,
                textAlign: TextAlign.right,
                style: AppTextStyles.arabicRegular12.copyWith(
                  color: AppColors.gray950,
                ),
              ),
              const SizedBox(height: 4),
            ],
            Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                width: AppPhoneTextField._totalWidth,
                child: Row(
                  children: [
                    _CountryCodeField(
                      width: AppPhoneTextField._codeWidth,
                      height: AppPhoneTextField._height,
                      radius: AppPhoneTextField._radius,
                      borderWidth: AppPhoneTextField._borderWidth,
                      paddingHorizontal: AppPhoneTextField._paddingHorizontal,
                      paddingVertical: AppPhoneTextField._paddingVertical,
                      countryCode: widget.countryCode,
                      countryFlag: widget.countryFlag,
                      colors: codeColors,
                    ),
                    const SizedBox(width: AppPhoneTextField._gap),
                    _PhoneNumberField(
                      width: AppPhoneTextField._phoneWidth,
                      height: AppPhoneTextField._height,
                      radius: AppPhoneTextField._radius,
                      borderWidth: AppPhoneTextField._borderWidth,
                      paddingHorizontal: AppPhoneTextField._paddingHorizontal,
                      paddingVertical: AppPhoneTextField._paddingVertical,
                      controller: _controller,
                      focusNode: _focusNode,
                      enabled: !isDisabled,
                      hintText: widget.hintText,
                      colors: phoneColors,
                      maxLength: widget.maxLength,
                      onChanged: widget.onChanged,
                      onSubmitted: widget.onSubmitted,
                    ),
                  ],
                ),
              ),
            ),
            if (widget.showSupportingText) ...[
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: AppPhoneTextField._phoneWidth,
                  child: Text(
                    _supportingText,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicRegular12.copyWith(
                      color: phoneColors.supportingColor,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CountryCodeField extends StatelessWidget {
  const _CountryCodeField({
    required this.width,
    required this.height,
    required this.radius,
    required this.borderWidth,
    required this.paddingHorizontal,
    required this.paddingVertical,
    required this.countryCode,
    required this.colors,
    this.countryFlag,
  });

  final double width;
  final double height;
  final double radius;
  final double borderWidth;
  final double paddingHorizontal;
  final double paddingVertical;
  final String countryCode;
  final Widget? countryFlag;
  final _CountryCodeColors colors;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgroundColor,
        borderRadius: BorderRadius.circular(radius),
        border: colors.showBorder
            ? Border.all(color: colors.borderColor, width: borderWidth)
            : null,
      ),
      child: SizedBox(
        width: width,
        height: height,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: paddingHorizontal,
            vertical: paddingVertical,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              countryFlag ?? const Text('🇸🇾', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 4),
              Text(
                countryCode,
                style: AppTextStyles.arabicRegular14.copyWith(
                  color: colors.textColor,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhoneNumberField extends StatelessWidget {
  const _PhoneNumberField({
    required this.width,
    required this.height,
    required this.radius,
    required this.borderWidth,
    required this.paddingHorizontal,
    required this.paddingVertical,
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.hintText,
    required this.colors,
    required this.maxLength,
    this.onChanged,
    this.onSubmitted,
  });

  final double width;
  final double height;
  final double radius;
  final double borderWidth;
  final double paddingHorizontal;
  final double paddingVertical;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final String hintText;
  final _PhoneFieldColors colors;
  final int maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgroundColor,
        borderRadius: BorderRadius.circular(radius),
        border: colors.showBorder
            ? Border.all(color: colors.borderColor, width: borderWidth)
            : null,
      ),
      child: SizedBox(
        width: width,
        height: height,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: paddingHorizontal,
            vertical: paddingVertical,
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: enabled,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(maxLength),
                  ],
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  textAlignVertical: TextAlignVertical.center,
                  style: AppTextStyles.arabicRegular14.copyWith(
                    color: colors.textColor,
                    height: 1.2,
                  ),
                  cursorColor: AppColors.primary500,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: hintText,
                    hintStyle: AppTextStyles.arabicRegular14.copyWith(
                      color: AppColors.gray400,
                      height: 1.2,
                    ),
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

class _PhoneFieldColors {
  const _PhoneFieldColors({
    required this.borderColor,
    required this.backgroundColor,
    required this.textColor,
    required this.supportingColor,
    required this.showBorder,
  });

  final Color borderColor;
  final Color backgroundColor;
  final Color textColor;
  final Color supportingColor;
  final bool showBorder;
}

class _CountryCodeColors {
  const _CountryCodeColors({
    required this.borderColor,
    required this.backgroundColor,
    required this.textColor,
    required this.showBorder,
  });

  final Color borderColor;
  final Color backgroundColor;
  final Color textColor;
  final bool showBorder;
}

_PhoneFieldColors _phoneFieldColorsFor(AppTextFieldState state) {
  switch (state) {
    case AppTextFieldState.enabled:
      return const _PhoneFieldColors(
        borderColor: AppColors.gray200,
        backgroundColor: AppColors.white,
        textColor: AppColors.gray400,
        supportingColor: AppColors.gray400,
        showBorder: true,
      );
    case AppTextFieldState.filled:
      return const _PhoneFieldColors(
        borderColor: AppColors.gray200,
        backgroundColor: AppColors.white,
        textColor: AppColors.primary500,
        supportingColor: AppColors.gray400,
        showBorder: true,
      );
    case AppTextFieldState.focused:
      return const _PhoneFieldColors(
        borderColor: AppColors.primary500,
        backgroundColor: AppColors.white,
        textColor: AppColors.primary500,
        supportingColor: AppColors.gray400,
        showBorder: true,
      );
    case AppTextFieldState.success:
      return const _PhoneFieldColors(
        borderColor: AppColors.success500,
        backgroundColor: AppColors.white,
        textColor: AppColors.success500,
        supportingColor: AppColors.success500,
        showBorder: true,
      );
    case AppTextFieldState.error:
      return const _PhoneFieldColors(
        borderColor: AppColors.error500,
        backgroundColor: AppColors.white,
        textColor: AppColors.error500,
        supportingColor: AppColors.error500,
        showBorder: true,
      );
    case AppTextFieldState.disabled:
      return const _PhoneFieldColors(
        borderColor: AppColors.transparent,
        backgroundColor: AppColors.gray100,
        textColor: AppColors.gray400,
        supportingColor: AppColors.gray400,
        showBorder: false,
      );
  }
}

_CountryCodeColors _countryCodeColorsFor(AppTextFieldState state) {
  switch (state) {
    case AppTextFieldState.disabled:
      return const _CountryCodeColors(
        borderColor: AppColors.transparent,
        backgroundColor: AppColors.white,
        textColor: AppColors.gray400,
        showBorder: false,
      );
    default:
      return const _CountryCodeColors(
        borderColor: AppColors.gray200,
        backgroundColor: AppColors.white,
        textColor: AppColors.gray950,
        showBorder: true,
      );
  }
}
