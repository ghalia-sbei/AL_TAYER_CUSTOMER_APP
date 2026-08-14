import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_toggle.dart';
import 'package:al_tayer_customer_app/core/widgets/profile_settings_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:al_tayer_customer_app/features/notifications/presentation/view_models/notification_settings/notification_settings_cubit.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  static const _appVersion = '1.01.2';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: const AppBarLogoBack(),
        body: SafeArea(
          child: BlocConsumer<NotificationSettingsCubit, NotificationSettingsState>(
            listenWhen: (previous, current) =>
                previous.errorMessage != current.errorMessage ||
                previous.successMessage != current.successMessage,
            listener: (context, state) {
              if (state.errorMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
                context.read<NotificationSettingsCubit>().clearMessages();
              } else if (state.successMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.successMessage!,
                  type: AppSnackbarType.success,
                );
                context.read<NotificationSettingsCubit>().clearMessages();
              }
            },
            builder: (context, state) {
              return Column(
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
                          toggleState: state.isEnabled
                              ? AppToggleState.active
                              : AppToggleState.inactive,
                          onToggleChanged: state.isSubmitting
                              ? null
                              : (enabled) {
                                  context
                                      .read<NotificationSettingsCubit>()
                                      .setEnabled(enabled);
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
              );
            },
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
