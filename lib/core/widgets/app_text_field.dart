import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum AppTextFieldState { enabled, filled, focused, success, error, disabled }

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.state,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.showLabel = true,
    this.showSupportingText = true,
    this.showLeftIcon = false,
    this.showRightIcon = false,
    this.label = 'عنوان كحقل',
    this.hintText = 'عنوان كحقل',
    this.supportingText = 'عنوان كحقل',
    this.supportingTextAlign = TextAlign.right,
    this.leftIcon,
    this.rightIcon,
    this.keyboardType,
    this.inputFormatters,
    this.obscureText = false,
    this.textInputAction,
    this.width = 370,
    this.minLines,
    this.maxLines = 1,
    this.textColor,
  });

  /// Use for preview/testing. When null, state is derived from focus and text.
  final AppTextFieldState? state;

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool readOnly;

  final bool showLabel;
  final bool showSupportingText;
  final bool showLeftIcon;
  final bool showRightIcon;

  final String label;
  final String hintText;
  final String supportingText;
  final TextAlign supportingTextAlign;
  final Widget? leftIcon;
  final Widget? rightIcon;

  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final double width;
  final int? minLines;
  final int maxLines;

  /// When set, overrides the state-derived input text color.
  final Color? textColor;

  static const double _height = 48;
  static const double _radius = 12;
  static const double _borderWidth = 1;
  static const double _paddingVertical = 8;
  static const double _paddingHorizontal = 12;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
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
  void didUpdateWidget(covariant AppTextField oldWidget) {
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

  _TextFieldColors get _colors {
    switch (_resolvedState) {
      case AppTextFieldState.enabled:
        return const _TextFieldColors(
          borderColor: AppColors.gray200,
          backgroundColor: AppColors.white,
          textColor: AppColors.gray400,
          supportingColor: AppColors.gray400,
          showBorder: true,
        );
      case AppTextFieldState.filled:
        return const _TextFieldColors(
          borderColor: AppColors.gray200,
          backgroundColor: AppColors.white,
          textColor: AppColors.primary500,
          supportingColor: AppColors.gray400,
          showBorder: true,
        );
      case AppTextFieldState.focused:
        return const _TextFieldColors(
          borderColor: AppColors.primary500,
          backgroundColor: AppColors.white,
          textColor: AppColors.primary500,
          supportingColor: AppColors.gray400,
          showBorder: true,
        );
      case AppTextFieldState.success:
        return const _TextFieldColors(
          borderColor: AppColors.success500,
          backgroundColor: AppColors.white,
          textColor: AppColors.success500,
          supportingColor: AppColors.success500,
          showBorder: true,
        );
      case AppTextFieldState.error:
        return const _TextFieldColors(
          borderColor: AppColors.error500,
          backgroundColor: AppColors.white,
          textColor: AppColors.error500,
          supportingColor: AppColors.error500,
          showBorder: true,
        );
      case AppTextFieldState.disabled:
        return const _TextFieldColors(
          borderColor: AppColors.transparent,
          backgroundColor: AppColors.gray200,
          textColor: AppColors.gray400,
          supportingColor: AppColors.gray400,
          showBorder: false,
        );
    }
  }

  bool get _isMultiline =>
      widget.maxLines > 1 || (widget.minLines != null && widget.minLines! > 1);

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    final isDisabled = _resolvedState == AppTextFieldState.disabled;

    final textField = TextField(
      controller: _controller,
      focusNode: _focusNode,
      enabled: !isDisabled,
      readOnly: widget.readOnly,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      keyboardType: widget.keyboardType ??
          (_isMultiline ? TextInputType.multiline : null),
      inputFormatters: widget.inputFormatters,
      obscureText: widget.obscureText,
      textInputAction: widget.textInputAction ??
          (_isMultiline ? TextInputAction.newline : null),
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      style: AppTextStyles.arabicRegular14.copyWith(
        color: widget.textColor ?? colors.textColor,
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
        hintText: widget.hintText,
        hintStyle: AppTextStyles.arabicRegular14.copyWith(
          color: AppColors.gray400,
          height: 1.2,
        ),
      ),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(
        width: widget.width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.backgroundColor,
                borderRadius: BorderRadius.circular(AppTextField._radius),
                border: colors.showBorder
                    ? Border.all(
                        color: colors.borderColor,
                        width: AppTextField._borderWidth,
                      )
                    : null,
              ),
              child: _isMultiline
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTextField._paddingHorizontal,
                        vertical: AppTextField._paddingVertical,
                      ),
                      child: textField,
                    )
                  : SizedBox(
                      height: AppTextField._height,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTextField._paddingHorizontal,
                          vertical: AppTextField._paddingVertical,
                        ),
                        child: Row(
                          children: [
                            if (widget.showRightIcon) ...[
                              widget.rightIcon ??
                                  Icon(
                                    Icons.search_rounded,
                                    color: colors.textColor,
                                    size: 20,
                                  ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(child: textField),
                            if (widget.showLeftIcon) ...[
                              const SizedBox(width: 8),
                              widget.leftIcon ??
                                  Icon(
                                    Icons.person_outline,
                                    color: colors.textColor,
                                    size: 20,
                                  ),
                            ],
                          ],
                        ),
                      ),
                    ),
            ),
            if (widget.showSupportingText) ...[
              const SizedBox(height: 4),
              Text(
                widget.supportingText,
                textAlign: widget.supportingTextAlign,
                style: AppTextStyles.arabicRegular12.copyWith(
                  color: colors.supportingColor,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TextFieldColors {
  const _TextFieldColors({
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
