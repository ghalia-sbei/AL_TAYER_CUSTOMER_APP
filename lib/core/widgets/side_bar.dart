import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/account_sidebar_card.dart';
import 'package:al_tayer_customer_app/core/widgets/logout_dialog.dart';
import 'package:al_tayer_customer_app/core/widgets/tab_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SideBar extends StatefulWidget {
  const SideBar({
    super.key,
    this.onTabSelected,
    this.onAccountTap,
    this.onLogoutFromThisDevice,
    this.onLogoutFromAllDevices,
    this.referralBadgeText,
  });

  static const double width = 260;

  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onAccountTap;
  final VoidCallback? onLogoutFromThisDevice;
  final VoidCallback? onLogoutFromAllDevices;
  final String? referralBadgeText;

  @override
  State<SideBar> createState() => _SideBarState();
}

class _SideBarState extends State<SideBar> {
  int? _selectedIndex;

  static const _tabs = [
    _SidebarTabItem(title: 'محفظتي', iconAsset: AppAssets.sidebarWalletIcon),
    _SidebarTabItem(title: 'طلباتي', iconAsset: AppAssets.sidebarOrdersIcon),
    _SidebarTabItem(
      title: 'عناويني',
      iconAsset: AppAssets.sidebarLocationsIcon,
    ),
    _SidebarTabItem(
      title: 'السائقين المفضلين',
      iconAsset: AppAssets.sidebarDriversIcon,
    ),
    _SidebarTabItem(title: 'كوبوناتي', iconAsset: AppAssets.sidebarCouponsIcon),
    _SidebarTabItem(
      title: 'دعوة الأصدقاء',
      iconAsset: AppAssets.sidebarUsersIcon,
    ),
    _SidebarTabItem(
      title: 'الإعدادات',
      iconAsset: AppAssets.sidebarSettingsIcon,
    ),
    _SidebarTabItem(
      title: 'تسجيل الخروج',
      iconAsset: AppAssets.sidebarLogoutIcon,
      isDestructive: true,
    ),
  ];

  void _handleTabTap(int index) {
    final tab = _tabs[index];

    if (tab.isDestructive) {
      LogoutDialog.show(
        context: context,
        onLogoutFromThisDevice: widget.onLogoutFromThisDevice,
        onLogoutFromAllDevices: widget.onLogoutFromAllDevices,
      );
      return;
    }

    setState(() => _selectedIndex = index);
    widget.onTabSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: AppColors.gray100,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SvgPicture.asset(
                    AppAssets.horizlogo,
                    height: 45,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 40),
                AccountSidebarCard(onTap: widget.onAccountTap),
                const SizedBox(height: 30),
                for (var index = 0; index < _tabs.length; index++) ...[
                  if (index > 0) const SizedBox(height: 8),
                  TabSidebar(
                    title: _tabs[index].title,
                    iconAsset: _tabs[index].iconAsset,
                    isSelected: _selectedIndex == index,
                    badgeText: _tabs[index].title == 'دعوة الأصدقاء' &&
                            widget.referralBadgeText?.isNotEmpty == true
                        ? widget.referralBadgeText
                        : null,
                    isDestructive: _tabs[index].isDestructive,
                    onTap: () => _handleTabTap(index),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarTabItem {
  const _SidebarTabItem({
    required this.title,
    required this.iconAsset,
    this.isDestructive = false,
  });

  final String title;
  final String iconAsset;
  final bool isDestructive;
}
