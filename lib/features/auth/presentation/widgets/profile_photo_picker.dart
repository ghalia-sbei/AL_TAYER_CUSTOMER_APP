import 'dart:io';

import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProfilePhotoPicker extends StatelessWidget {
  const ProfilePhotoPicker({
    super.key,
    this.imagePath,
    this.imageUrl,
    this.onTap,
    this.onClear,
  });

  final String? imagePath;
  final String? imageUrl;
  final VoidCallback? onTap;

  /// Shown as an X on the top-right whenever an image is displayed.
  final VoidCallback? onClear;

  static const double _size = 140;
  static const double _radius = 16;
  static const double _badgeSize = 40;
  static const double _clearSize = 28;

  bool get _hasLocalImage => imagePath != null && imagePath!.isNotEmpty;

  bool get _hasRemoteImage => imageUrl != null && imageUrl!.trim().isNotEmpty;

  bool get _hasImage => _hasLocalImage || _hasRemoteImage;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: _size,
        height: _size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(_radius),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: AppColors.gray50,
                      borderRadius: BorderRadius.circular(_radius),
                      border: Border.all(
                        color:
                            _hasImage ? AppColors.accent500 : AppColors.gray200,
                        width: 2,
                      ),
                    ),
                    child:
                        _hasImage ? _buildImageContent() : _buildPlaceholder(),
                  ),
                ),
              ),
            ),
            if (onClear != null && _hasImage)
              Positioned(
                top: -6,
                right: -6,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onClear,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: _clearSize,
                      height: _clearSize,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.gray200),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gray950.withValues(alpha: 0.12),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: AppColors.gray700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerIcon({required Color color, double size = 28}) {
    return SvgPicture.asset(
      AppAssets.imagePickerIcon,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildPickerIcon(color: AppColors.gray400),
        const SizedBox(height: 8),
        Text(
          'أضف صورة',
          textAlign: TextAlign.center,
          style: AppTextStyles.arabicRegular12.copyWith(
            color: AppColors.gray400,
          ),
        ),
        Text(
          'اختياري',
          textAlign: TextAlign.center,
          style: AppTextStyles.arabicRegular12.copyWith(
            color: AppColors.gray400,
          ),
        ),
      ],
    );
  }

  Widget _buildImageContent() {
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: _hasLocalImage
              ? Image.file(
                  File(imagePath!),
                  width: _size,
                  height: _size,
                  fit: BoxFit.cover,
                )
              : Image.network(
                  imageUrl!,
                  width: _size,
                  height: _size,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildPlaceholder(),
                ),
        ),
        Positioned(
          right: -12,
          bottom: -8,
          child: Container(
            width: _badgeSize,
            height: _badgeSize,
            decoration: const BoxDecoration(
              color: AppColors.accent500,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: _buildPickerIcon(color: AppColors.accent50, size: 20),
          ),
        ),
      ],
    );
  }
}
