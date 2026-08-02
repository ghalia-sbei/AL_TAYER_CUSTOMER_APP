import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_toggle.dart';
import 'package:al_tayer_customer_app/core/widgets/profile_settings_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  static const _appVersion = '1.01.2';

  var _notificationsEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarHome(
          onNotificationPressed: () =>
              context.pushNamed(RouteNames.notifications),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  children: [
                    ProfileSettingsCard(
                      title: 'تفعيل الإشعارات',
                      iconAsset: AppAssets.profileNotificationIcon,
                      trailing: ProfileSettingsCardTrailing.withToggle,
                      toggleState: _notificationsEnabled
                          ? AppToggleState.active
                          : AppToggleState.inactive,
                      onToggleChanged: (enabled) {
                        setState(() => _notificationsEnabled = enabled);
                      },
                    ),
                    const SizedBox(height: 8),
                    ProfileSettingsCard(
                      title: 'مركز الدعم',
                      iconAsset: AppAssets.profileSupportIcon,
                      onTap: () =>
                          context.pushNamed(RouteNames.supportCenter),
                    ),
                    const SizedBox(height: 8),
                    ProfileSettingsCard(
                      title: 'شروط الاستخدام',
                      iconAsset: AppAssets.profilePrivacyPolicyIcon,
                      onTap: () => context.pushNamed(RouteNames.termsOfUse),
                    ),
                    const SizedBox(height: 8),
                    ProfileSettingsCard(
                      title: 'الأسئلة الشائعة',
                      iconAsset: AppAssets.profileFaqIcon,
                      onTap: () => context.pushNamed(RouteNames.faqs),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 24),
                child: _VersionFooter(version: _appVersion),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VersionFooter extends StatelessWidget {
  const _VersionFooter({required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'نسخة المستخدم',
          style: AppTextStyles.arabicBold20.copyWith(
            color: AppColors.accent500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.accent100,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            version,
            style: AppTextStyles.arabicBold16.copyWith(
              color: AppColors.accent500,
            ),
          ),
        ),
      ],
    );
  }
}
