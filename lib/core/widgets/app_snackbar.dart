import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/errors/failure.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum AppSnackbarType { defaultType, time, warning, success, error }

class AppSnackbar extends StatelessWidget {
  const AppSnackbar({
    super.key,
    required this.text,
    this.type = AppSnackbarType.error,
    this.showIcon = true,
    this.showDismiss = true,
    this.subtitle,
    this.showSubtitle = false,
    this.onDismiss,
  });

  final String text;
  final AppSnackbarType type;
  final bool showIcon;
  final bool showDismiss;
  final String? subtitle;
  final bool showSubtitle;
  final VoidCallback? onDismiss;

  static void show(
    BuildContext context, {
    required String text,
    AppSnackbarType type = AppSnackbarType.error,
    bool showIcon = true,
    String? subtitle,
    bool showSubtitle = false,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: 16 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        padding: EdgeInsets.zero,
        backgroundColor: AppColors.transparent,
        elevation: 0,
        duration: duration,
        content: AppSnackbar(
          text: text,
          type: type,
          showIcon: showIcon,
          subtitle: subtitle,
          showSubtitle: showSubtitle,
          onDismiss: messenger.hideCurrentSnackBar,
        ),
      ),
    );
  }

  static void showFailure(
    BuildContext context,
    Failure failure, {
    bool showIcon = true,
    String? subtitle,
    bool showSubtitle = false,
  }) {
    show(
      context,
      text: failure.message,
      type: _typeForFailure(failure),
      showIcon: showIcon,
      subtitle: subtitle,
      showSubtitle: showSubtitle,
    );
  }

  static AppSnackbarType _typeForFailure(Failure failure) {
    if (failure is ValidationFailure) {
      return AppSnackbarType.warning;
    }
    if (failure is NetworkFailure) {
      return AppSnackbarType.error;
    }
    return AppSnackbarType.error;
  }

  @override
  Widget build(BuildContext context) {
    final style = _styleForType(type);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: style.borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (showIcon) ...[
              SvgPicture.asset(style.iconAsset, width: 20, height: 20),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    text,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.arabicRegular12.copyWith(
                      color: style.foregroundColor,
                    ),
                  ),
                  if (showSubtitle &&
                      subtitle != null &&
                      subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      textAlign: TextAlign.right,
                      style: AppTextStyles.arabicRegular12.copyWith(
                        color: style.foregroundColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showDismiss) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onDismiss,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.chevron_left,
                    size: 20,
                    color: style.foregroundColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  _AppSnackbarStyle _styleForType(AppSnackbarType type) {
    return switch (type) {
      AppSnackbarType.defaultType => const _AppSnackbarStyle(
        backgroundColor: AppColors.primary50,
        borderColor: AppColors.primary500,
        foregroundColor: AppColors.primary700,
        iconAsset: AppAssets.snackbarDefaultIcon,
      ),
      AppSnackbarType.time => const _AppSnackbarStyle(
        backgroundColor: AppColors.primary50,
        borderColor: AppColors.primary400,
        foregroundColor: AppColors.primary600,
        iconAsset: AppAssets.snackbarTimeIcon,
      ),
      AppSnackbarType.warning => const _AppSnackbarStyle(
        backgroundColor: AppColors.warning50,
        borderColor: AppColors.warning400,
        foregroundColor: AppColors.warning700,
        iconAsset: AppAssets.snackbarWarningIcon,
      ),
      AppSnackbarType.success => const _AppSnackbarStyle(
        backgroundColor: AppColors.success50,
        borderColor: AppColors.success400,
        foregroundColor: AppColors.success700,
        iconAsset: AppAssets.snackbarSuccessIcon,
      ),
      AppSnackbarType.error => const _AppSnackbarStyle(
        backgroundColor: AppColors.error50,
        borderColor: AppColors.error300,
        foregroundColor: AppColors.error700,
        iconAsset: AppAssets.snackbarErrorIcon,
      ),
    };
  }
}

class _AppSnackbarStyle {
  const _AppSnackbarStyle({
    required this.backgroundColor,
    required this.borderColor,
    required this.foregroundColor,
    required this.iconAsset,
  });

  final Color backgroundColor;
  final Color borderColor;
  final Color foregroundColor;
  final String iconAsset;
}
