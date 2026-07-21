import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

enum AppButtonType { primary, secondary, tertiary }

enum AppButtonSize { small, medium, large }

enum AppButtonIconPosition { left, right }

enum AppButtonState { enabled, disabled, pressed }

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = AppButtonType.primary,
    this.size = AppButtonSize.large,
    this.icon,
    this.showText = true,
    this.showIcon = false,
    this.iconPosition = AppButtonIconPosition.left,
    this.state,
    this.width,
    this.isExpanded = false,
    this.buttonHeight,
    this.horizontalPadding,
    this.borderRadius,
    this.foregroundColor,
    this.backgroundColor,
    this.borderColor,
    this.pressedBackgroundColor,
    this.textStyle,
  });

  final String text;
  final VoidCallback? onPressed;

  final AppButtonType type;
  final AppButtonSize size;

  final Widget? icon;
  final bool showText;
  final bool showIcon;
  final AppButtonIconPosition iconPosition;

  /// Use this only for component preview/testing.
  /// In real screens, pressed state should happen automatically.
  final AppButtonState? state;

  final double? width;
  final bool isExpanded;
  final double? buttonHeight;
  final double? horizontalPadding;
  final double? borderRadius;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? pressedBackgroundColor;
  final TextStyle? textStyle;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  bool get _isDisabled {
    if (widget.state == AppButtonState.disabled) return true;
    return widget.onPressed == null;
  }

  bool get _isPressedState {
    if (widget.state == AppButtonState.pressed) return true;
    return _isPressed;
  }

  _ButtonDimensions get _dimensions {
    final base = switch (widget.size) {
      AppButtonSize.small => const _ButtonDimensions(
        height: 24,
        horizontalPadding: 12,
        radius: 4,
        fontSize: 10,
        iconSize: 12,
        gap: 4,
      ),
      AppButtonSize.medium => const _ButtonDimensions(
        height: 32,
        horizontalPadding: 18,
        radius: 5,
        fontSize: 12,
        iconSize: 14,
        gap: 6,
      ),
      AppButtonSize.large => const _ButtonDimensions(
        height: 44,
        horizontalPadding: 24,
        radius: 12,
        fontSize: 14,
        iconSize: 16,
        gap: 8,
      ),
    };

    return _ButtonDimensions(
      height: widget.buttonHeight ?? base.height,
      horizontalPadding: widget.horizontalPadding ?? base.horizontalPadding,
      radius: widget.borderRadius ?? base.radius,
      fontSize: base.fontSize,
      iconSize: base.iconSize,
      gap: base.gap,
    );
  }

  Color get _backgroundColor {
    if (_isDisabled) {
      return widget.type == AppButtonType.tertiary
          ? AppColors.transparent
          : AppColors.gray200;
    }

    if (widget.backgroundColor != null) {
      if (_isPressedState && widget.pressedBackgroundColor != null) {
        return widget.pressedBackgroundColor!;
      }
      return widget.backgroundColor!;
    }

    switch (widget.type) {
      case AppButtonType.primary:
        return _isPressedState ? AppColors.primary700 : AppColors.primary500;

      case AppButtonType.secondary:
        return _isPressedState ? AppColors.primary50 : AppColors.white;

      case AppButtonType.tertiary:
        return AppColors.transparent;
    }
  }

  Color get _foregroundColor {
    if (_isDisabled) {
      return AppColors.gray300;
    }

    if (widget.foregroundColor != null) {
      return widget.foregroundColor!;
    }

    switch (widget.type) {
      case AppButtonType.primary:
        return AppColors.white;

      case AppButtonType.secondary:
      case AppButtonType.tertiary:
        return _isPressedState ? AppColors.primary700 : AppColors.primary500;
    }
  }

  Border? get _border {
    if (widget.type != AppButtonType.secondary) return null;

    return Border.all(
      color:
          widget.borderColor ??
          (_isDisabled ? AppColors.gray200 : AppColors.primary500),
      width: 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dimensions = _dimensions;

    final buttonChild = _buildContent(dimensions);

    return MouseRegion(
      cursor: _isDisabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _isDisabled ? null : widget.onPressed,
        onTapDown: _isDisabled
            ? null
            : (_) {
                setState(() => _isPressed = true);
              },
        onTapUp: _isDisabled
            ? null
            : (_) {
                setState(() => _isPressed = false);
              },
        onTapCancel: _isDisabled
            ? null
            : () {
                setState(() => _isPressed = false);
              },
        child: widget.isExpanded
            ? AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: widget.width ?? double.infinity,
                height: dimensions.height,
                padding: EdgeInsets.symmetric(
                  horizontal: widget.showText
                      ? dimensions.horizontalPadding
                      : 0,
                ),
                decoration: BoxDecoration(
                  color: _backgroundColor,
                  borderRadius: BorderRadius.circular(dimensions.radius),
                  border: _border,
                ),
                child: Center(child: buttonChild),
              )
            : IntrinsicWidth(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: widget.width,
                  height: dimensions.height,
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.showText
                        ? dimensions.horizontalPadding
                        : 0,
                  ),
                  decoration: BoxDecoration(
                    color: _backgroundColor,
                    borderRadius: BorderRadius.circular(dimensions.radius),
                    border: _border,
                  ),
                  child: Center(child: buttonChild),
                ),
              ),
      ),
    );
  }

  Widget _buildContent(_ButtonDimensions dimensions) {
    final textStyle =
        (widget.textStyle ??
                AppTextStyles.arabicBold14.copyWith(
                  fontSize: dimensions.fontSize,
                ))
            .copyWith(
              color: _foregroundColor,
              height: 1,
              leadingDistribution: TextLeadingDistribution.even,
            );

    final textWidget = widget.showText
        ? Text(
            widget.text,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
            style: textStyle,
          )
        : const SizedBox.shrink();

    final iconWidget = widget.showIcon && widget.icon != null
        ? IconTheme(
            data: IconThemeData(
              color: _foregroundColor,
              size: dimensions.iconSize,
            ),
            child: widget.icon!,
          )
        : const SizedBox.shrink();

    if (!widget.showIcon || widget.icon == null) {
      if (widget.isExpanded) {
        return SizedBox(width: double.infinity, child: textWidget);
      }
      return textWidget;
    }

    if (!widget.showText) {
      return iconWidget;
    }

    final children = widget.iconPosition == AppButtonIconPosition.left
        ? [iconWidget, SizedBox(width: dimensions.gap), textWidget]
        : [textWidget, SizedBox(width: dimensions.gap), iconWidget];

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
  }
}

class _ButtonDimensions {
  const _ButtonDimensions({
    required this.height,
    required this.horizontalPadding,
    required this.radius,
    required this.fontSize,
    required this.iconSize,
    required this.gap,
  });

  final double height;
  final double horizontalPadding;
  final double radius;
  final double fontSize;
  final double iconSize;
  final double gap;
}
