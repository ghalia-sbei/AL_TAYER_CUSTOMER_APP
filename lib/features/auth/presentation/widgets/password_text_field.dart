import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PasswordTextField extends StatelessWidget {
  const PasswordTextField({
    super.key,
    required this.controller,
    required this.isVisible,
    required this.onVisibilityToggle,
    this.onChanged,
    this.hintText = 'كلمة المرور',
    this.width = 370,
  });

  final TextEditingController controller;
  final bool isVisible;
  final VoidCallback onVisibilityToggle;
  final ValueChanged<String>? onChanged;
  final String hintText;
  final double width;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      showLabel: false,
      showSupportingText: false,
      showLeftIcon: true,
      hintText: hintText,
      obscureText: !isVisible,
      width: width,
      onChanged: onChanged,
      leftIcon: GestureDetector(
        onTap: onVisibilityToggle,
        behavior: HitTestBehavior.opaque,
        child: SvgPicture.asset(
          isVisible ? AppAssets.eyeOpenedIcon : AppAssets.eyeClosedIcon,
          width: 20,
          height: 20,
          colorFilter: const ColorFilter.mode(
            AppColors.gray400,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
