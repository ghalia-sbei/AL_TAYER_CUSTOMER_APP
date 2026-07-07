import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SpecialArrowIcon extends StatelessWidget {
  const SpecialArrowIcon({
    super.key,
    required this.color,
    this.size = 16,
  });

  final Color color;
  final double size;

  static const String assetPath =
      'assets/icons/button icons/special arrow.svg';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
