import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/appbar_segmented_tabs.dart';
import 'package:al_tayer_customer_app/core/widgets/appbar_top.dart';
import 'package:al_tayer_customer_app/core/widgets/special_arrow_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppBarIcons {
  AppBarIcons._();

  static const String save = AppAssets.appBarSaveIcon;
  static const String map = AppAssets.appBarMapIcon;
  static const String gallery = AppAssets.appBarGalleryIcon;
  static const String support = AppAssets.appBarSupportIcon;
  static const String cancel = AppAssets.appBarCancelIcon;
  static const String menu = AppAssets.appBarMenuIcon;
  static const String notification = AppAssets.appBarNotificationIcon;
}

class AppBackIconButton extends StatelessWidget {
  const AppBackIconButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed ?? () => Navigator.of(context).maybePop(),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.gray50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary600, width: 1),
        ),
        child: Center(
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..scaleByDouble(-1.0, 1.0, 1.0, 1.0),
            child: const SpecialArrowIcon(
              color: AppColors.primary500,
              size: 16,
            ),
          ),
        ),
      ),
    );
  }
}

class AppBarIcon extends StatelessWidget {
  const AppBarIcon({
    super.key,
    required this.assetPath,
    this.color = AppColors.primary500,
    this.size = 24,
    this.colorize = true,
  });

  final String assetPath;
  final Color color;
  final double size;
  final bool colorize;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      colorFilter: colorize ? ColorFilter.mode(color, BlendMode.srcIn) : null,
    );
  }
}

/// Title centered + back button (right in RTL).
class AppBarTitleBack extends StatelessWidget implements PreferredSizeWidget {
  const AppBarTitleBack({
    super.key,
    required this.title,
    this.onBackPressed,
    this.titleStyle,
    this.height = 72,
    this.backgroundColor = AppColors.gray100,
  });

  final String title;
  final VoidCallback? onBackPressed;
  final TextStyle? titleStyle;
  final double height;
  final Color backgroundColor;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return AppBarTop(
      height: height,
      backgroundColor: backgroundColor,
      titleWidget: Text(
        title,
        textAlign: TextAlign.center,
        style:
            titleStyle ??
            AppTextStyles.arabicBold18.copyWith(color: AppColors.primary800),
      ),
      trailing: AppBackIconButton(onPressed: onBackPressed),
    );
  }
}

/// 1) Title + left icon + back/action button (right)
class AppBarTitleIconBack extends StatelessWidget
    implements PreferredSizeWidget {
  const AppBarTitleIconBack({
    super.key,
    required this.title,
    required this.leadingAssetPath,
    this.onLeadingPressed,
    this.onBackPressed,
    this.trailing,
    this.leadingColorize = true,
    this.backgroundColor = AppColors.gray100,
    this.height = 72,
    this.titleStyle,
  });

  final String title;
  final String leadingAssetPath;
  final VoidCallback? onLeadingPressed;
  final VoidCallback? onBackPressed;
  final Widget? trailing;
  final bool leadingColorize;
  final Color backgroundColor;
  final double height;
  final TextStyle? titleStyle;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return AppBarTop(
      height: height,
      backgroundColor: backgroundColor,
      titleWidget: Text(
        title,
        textAlign: TextAlign.center,
        style:
            titleStyle ??
            AppTextStyles.arabicBold18.copyWith(color: AppColors.primary800),
      ),
      leading: InkWell(
        onTap: onLeadingPressed,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AppBarIcon(
              assetPath: leadingAssetPath,
              colorize: leadingColorize,
              size: 24,
            ),
          ),
        ),
      ),
      trailing: trailing ?? AppBackIconButton(onPressed: onBackPressed),
    );
  }
}

/// 2) Search bar + back button (right)
class AppBarSearchBack extends StatelessWidget implements PreferredSizeWidget {
  const AppBarSearchBack({
    super.key,
    this.controller,
    this.hintText = 'نقطة التعبئة',
    this.onBackPressed,
    this.onChanged,
    this.onSubmitted,
    this.readOnly = false,
    this.enabled = true,
    this.height = 56,
    this.topPadding = 16,
  });

  final TextEditingController? controller;
  final String hintText;
  final VoidCallback? onBackPressed;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool readOnly;
  final bool enabled;
  final double height;
  final double topPadding;

  @override
  Size get preferredSize => Size.fromHeight(height + topPadding);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.gray100,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(top: topPadding),
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                textDirection: TextDirection.rtl,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AppBackIconButton(onPressed: onBackPressed),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppTextField(
                      controller: controller,
                      onChanged: readOnly ? null : onChanged,
                      onSubmitted: readOnly ? null : onSubmitted,
                      enabled: enabled,
                      readOnly: readOnly,
                      textInputAction: TextInputAction.done,
                      showLabel: false,
                      showSupportingText: false,
                      showRightIcon: true,
                      hintText: hintText,
                      width: double.infinity,
                      rightIcon: const AppBarIcon(
                        assetPath: AppAssets.searchIcon,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 3) Title + tabs + back button (right)
class AppBarTitleTabsBack extends StatelessWidget
    implements PreferredSizeWidget {
  const AppBarTitleTabsBack({
    super.key,
    required this.title,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.onBackPressed,
    this.backgroundColor = AppColors.gray100,
    this.height = 56,
    this.bottomHeight = 44,
    this.titleStyle,
  });

  static const double _tabsTopGap = 8;

  final String title;
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final VoidCallback? onBackPressed;
  final Color backgroundColor;
  final double height;
  final double bottomHeight;
  final TextStyle? titleStyle;

  @override
  Size get preferredSize =>
      Size.fromHeight(height + _tabsTopGap + bottomHeight);

  @override
  Widget build(BuildContext context) {
    return AppBarTop(
      height: height,
      backgroundColor: backgroundColor,
      titleWidget: Text(
        title,
        textAlign: TextAlign.center,
        style:
            titleStyle ??
            AppTextStyles.arabicBold18.copyWith(color: AppColors.primary800),
      ),
      trailing: AppBackIconButton(onPressed: onBackPressed),
      bottomHeight: _tabsTopGap + bottomHeight,
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: _tabsTopGap),
          Expanded(
            child: AppBarSegmentedTabs(
              selectedIndex: selectedIndex,
              labels: labels,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

/// 4) Onboarding: skip on left + logo centered
class AppBarOnboarding extends StatelessWidget implements PreferredSizeWidget {
  const AppBarOnboarding({super.key, this.onSkip});

  final VoidCallback? onSkip;

  @override
  Size get preferredSize => const Size.fromHeight(86);

  @override
  Widget build(BuildContext context) {
    return AppBarTop(
      height: 86,
      titleWidget: SvgPicture.asset(
        AppAssets.horizlogo,
        height: 45,
        fit: BoxFit.contain,
      ),
      leading: AppButton(
        text: 'تخطي',
        type: AppButtonType.tertiary,
        size: AppButtonSize.medium,
        foregroundColor: AppColors.gray400,
        textStyle: AppTextStyles.arabicBold16,
        showIcon: true,
        iconPosition: AppButtonIconPosition.left,
        icon: const SpecialArrowIcon(color: AppColors.gray400),
        onPressed: onSkip,
      ),
    );
  }
}

/// 5) Logo centered + back button (right)
class AppBarLogoBack extends StatelessWidget implements PreferredSizeWidget {
  const AppBarLogoBack({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(86);

  @override
  Widget build(BuildContext context) {
    return AppBarTop(
      height: 86,
      titleWidget: SvgPicture.asset(
        AppAssets.horizlogo,
        height: 45,
        fit: BoxFit.contain,
      ),
      trailing: const AppBackIconButton(),
    );
  }
}

/// Logo centered only.
class AppBarLogoOnly extends StatelessWidget implements PreferredSizeWidget {
  const AppBarLogoOnly({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(86);

  @override
  Widget build(BuildContext context) {
    return AppBarTop(
      height: 86,
      titleWidget: SvgPicture.asset(
        AppAssets.horizlogo,
        height: 45,
        fit: BoxFit.contain,
      ),
    );
  }
}

/// 7) Home: left icon + centered logo + right icon
class AppBarHome extends StatelessWidget implements PreferredSizeWidget {
  const AppBarHome({
    super.key,
    this.onMenuPressed,
    this.onNotificationPressed,
    this.unreadNotificationsCount = 0,
  });

  final VoidCallback? onMenuPressed;
  final VoidCallback? onNotificationPressed;
  final int unreadNotificationsCount;

  @override
  Size get preferredSize => const Size.fromHeight(86);

  @override
  Widget build(BuildContext context) {
    return AppBarTop(
      height: 86,
      leading: GestureDetector(
        onTap: onNotificationPressed,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Align(
                alignment: Alignment.center,
                child: AppBarIcon(
                  assetPath: AppBarIcons.notification,
                  size: 24,
                  colorize: false,
                ),
              ),
              if (unreadNotificationsCount > 0)
                Positioned(
                  top: 0,
                  right: 0,
                  child: _NotificationBadge(count: unreadNotificationsCount),
                ),
            ],
          ),
        ),
      ),
      titleWidget: SvgPicture.asset(
        AppAssets.horizlogo,
        height: 45,
        fit: BoxFit.contain,
      ),
      trailing: GestureDetector(
        onTap: onMenuPressed,
        behavior: HitTestBehavior.opaque,
        child: const AppBarIcon(
          assetPath: AppBarIcons.menu,
          size: 24,
          colorize: false,
        ),
      ),
    );
  }
}

class _NotificationBadge extends StatelessWidget {
  const _NotificationBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : '$count';
    return Container(
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.accent500,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.white, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppTextStyles.arabicBold8.copyWith(
          color: AppColors.white,
          height: 1,
        ),
      ),
    );
  }
}
