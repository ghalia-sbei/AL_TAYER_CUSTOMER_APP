import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/appbar_segmented_tabs.dart';
import 'package:al_tayer_customer_app/core/widgets/appbar_top.dart';
import 'package:al_tayer_customer_app/core/widgets/special_arrow_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppBarIcons {
  AppBarIcons._();

  static const String save = 'assets/icons/appbar icons/save.svg';
  static const String map = 'assets/icons/appbar icons/map.svg';
  static const String gallery = 'assets/icons/appbar icons/gallery.svg';
  static const String support = 'assets/icons/appbar icons/support.svg';
  static const String cancel = 'assets/icons/appbar icons/cancel.svg';
  static const String mtn = 'assets/icons/appbar icons/mtn.svg';
  static const String menu = 'assets/icons/appbar icons/menu.svg';
  static const String notification =
      'assets/icons/appbar icons/notification.svg';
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
  });

  final String title;
  final VoidCallback? onBackPressed;
  final TextStyle? titleStyle;
  final double height;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return AppBarTop(
      height: height,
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

/// 1) Title + left icon + back button (right)
class AppBarTitleIconBack extends StatelessWidget
    implements PreferredSizeWidget {
  const AppBarTitleIconBack({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return const AppBarTop(
      title: 'اسم الصفحة',
      leading: AppBarIcon(assetPath: AppBarIcons.save),
      trailing: AppBackIconButton(),
    );
  }
}

/// 2) Search bar + back button (right)
class AppBarSearchBack extends StatelessWidget implements PreferredSizeWidget {
  const AppBarSearchBack({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBarTop(
      titleWidget: Container(
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gray200),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: const [
            Expanded(
              child: Text(
                'نقطة التعبئة',
                textAlign: TextAlign.right,
                style: TextStyle(color: AppColors.gray400),
              ),
            ),
            SizedBox(width: 8),
            AppBarIcon(assetPath: AppBarIcons.map, size: 20),
          ],
        ),
      ),
      trailing: const AppBackIconButton(),
    );
  }
}

/// 3) Title + tabs + back button (right)
class AppBarTitleTabsBack extends StatelessWidget
    implements PreferredSizeWidget {
  const AppBarTitleTabsBack({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(56 + 44);

  @override
  Widget build(BuildContext context) {
    return AppBarTop(
      height: 56,
      title: 'اسم الصفحة',
      trailing: const AppBackIconButton(),
      bottomHeight: 44,
      bottom: AppBarSegmentedTabs(
        selectedIndex: 1,
        labels: const ['تاب 1', 'تاب 2'],
        onChanged: (_) {},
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

/// 6) MTN icon centered + back button (right)
class AppBarMtnBack extends StatelessWidget implements PreferredSizeWidget {
  const AppBarMtnBack({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(86);

  @override
  Widget build(BuildContext context) {
    return const AppBarTop(
      height: 86,
      titleWidget: AppBarIcon(assetPath: AppBarIcons.mtn, size: 56),
      trailing: AppBackIconButton(),
    );
  }
}

/// 7) Home: left icon + centered logo + right icon
class AppBarHome extends StatelessWidget implements PreferredSizeWidget {
  const AppBarHome({super.key, this.onMenuPressed, this.onNotificationPressed});

  final VoidCallback? onMenuPressed;
  final VoidCallback? onNotificationPressed;

  @override
  Size get preferredSize => const Size.fromHeight(86);

  @override
  Widget build(BuildContext context) {
    return AppBarTop(
      height: 86,
      leading: GestureDetector(
        onTap: onNotificationPressed,
        behavior: HitTestBehavior.opaque,
        child: const AppBarIcon(
          assetPath: AppBarIcons.notification,
          size: 24,
          colorize: false,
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
