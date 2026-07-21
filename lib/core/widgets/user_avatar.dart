import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.imageUrl,
    this.size = 48,
    this.borderRadius = 12,
    this.borderWidth = 1.5,
    this.borderColor = AppColors.accent500,
  });

  final String? imageUrl;
  final double size;
  final double borderRadius;
  final double borderWidth;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final hasRemoteImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: borderWidth),
        color: AppColors.gray100,
      ),
      clipBehavior: Clip.antiAlias,
      child: hasRemoteImage
          ? Image.network(
              imageUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _DefaultAvatar(size: size),
            )
          : _DefaultAvatar(size: size),
    );
  }
}

class _DefaultAvatar extends StatelessWidget {
  const _DefaultAvatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      AppAssets.sidebarDefaultAvatar,
      width: size,
      height: size,
      fit: BoxFit.cover,
    );
  }
}
