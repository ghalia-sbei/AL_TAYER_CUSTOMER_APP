import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

enum AppToggleState { inactive, disabled, active, alwaysEnabled }

class AppToggle extends StatelessWidget {
  const AppToggle({
    super.key,
    required this.state,
    this.onChanged,
  });

  final AppToggleState state;
  final ValueChanged<bool>? onChanged;

  static const double _width = 30;
  static const double _height = 16;
  static const double _thumbTop = 2;
  static const double _thumbLeft = 1.5;
  static const double _thumbSize = _height - (_thumbTop * 2);

  bool get _isOn =>
      state == AppToggleState.active ||
      state == AppToggleState.alwaysEnabled;

  bool get _isInteractive =>
      state == AppToggleState.inactive || state == AppToggleState.active;

  Color get _trackColor {
    switch (state) {
      case AppToggleState.inactive:
        return AppColors.gray400;
      case AppToggleState.disabled:
        return AppColors.gray500;
      case AppToggleState.active:
        return AppColors.primary500;
      case AppToggleState.alwaysEnabled:
        return AppColors.primary800;
    }
  }

  Color get _thumbColor {
    switch (state) {
      case AppToggleState.inactive:
        return AppColors.gray50;
      case AppToggleState.disabled:
        return AppColors.gray700;
      case AppToggleState.active:
        return AppColors.primary50;
      case AppToggleState.alwaysEnabled:
        return AppColors.primary600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final thumbLeft = _isOn
        ? _thumbLeft
        : _width - _thumbSize - _thumbLeft;

    return GestureDetector(
      onTap: _isInteractive
          ? () => onChanged?.call(!_isOn)
          : null,
      child: SizedBox(
        width: _width,
        height: _height,
        child: Stack(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: _trackColor,
                borderRadius: BorderRadius.circular(_height / 2),
              ),
              child: const SizedBox.expand(),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              top: _thumbTop,
              left: thumbLeft,
              child: Container(
                width: _thumbSize,
                height: _thumbSize,
                decoration: BoxDecoration(
                  color: _thumbColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
