import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/core/widgets/profile_settings_card.dart';
import 'package:al_tayer_customer_app/core/widgets/user_avatar.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/customer_profile_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  static const _profileImageSize = 120.0;
  static const String _defaultName = 'مستخدم';
  static const String _roleLabel = 'مستخدم';

  final AuthSessionService _authSession = getIt<AuthSessionService>();
  final CustomerProfileService _customerProfileService =
      getIt<CustomerProfileService>();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final result = await _customerProfileService.ensureProfileLoaded();
    if (!mounted) {
      return;
    }

    result.fold(
      (failure) => AppSnackbar.showFailure(context, failure),
      (_) {},
    );
  }

  static void _showDeleteAccountDialog(BuildContext context) {
    CustomDialog.show(
      context: context,
      title: '!خطوة صعبة علينا 💔',
      subtitle:
          'حذف حسابك يعني خسارة كل سجل شحناتك، بياناتك، والمبالغ الموجودة بمحفظتك بشكل نهائي وما عاد فيك تسترجعها. متأكد بدك تحذفه؟',
      primaryButtonText: 'تراجع',
      secondaryButtonText: 'حذف الحساب',
      secondaryButtonType: AppButtonType.primary,
      secondaryBackgroundColor: AppColors.error500,
      secondaryForegroundColor: AppColors.white,
      onPrimaryPressed: () {},
      onSecondaryPressed: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: const AppBarHome(),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([
              _authSession,
              _customerProfileService,
            ]),
            builder: (context, _) {
              final user = _authSession.currentUser;
              final name = user?.fullName.isNotEmpty == true
                  ? user!.fullName
                  : _defaultName;
              final phoneNumber = user?.phoneNumber;
              final email = user?.email;
              final hasEmail = email != null && email.isNotEmpty;

              if (_customerProfileService.isLoading && user == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    _ProfileHeader(
                      name: name,
                      roleLabel: _roleLabel,
                      imageUrl: user?.avatar,
                    ),
                    const SizedBox(height: 30),
                    ProfileSettingsCard(
                      title: 'المعلومات الشخصية',
                      subtitle: 'آخر تعديل: 17/07/2026',
                      showSubtitle: true,
                      hasIcon: true,
                      iconAsset: AppAssets.profilePersonalInfoIcon,
                      onTap: () =>
                          context.pushNamed(RouteNames.profilePersonalInfo),
                    ),
                    const SizedBox(height: 8),
                    ProfileSettingsCard(
                      title: 'تغيير كلمة المرور',
                      subtitle: 'آخر تعديل: 17/07/2026',
                      showSubtitle: true,
                      hasIcon: true,
                      iconAsset: AppAssets.profilePasswordIcon,
                      onTap: () =>
                          context.pushNamed(RouteNames.profileChangePassword),
                    ),
                    const SizedBox(height: 8),
                    ProfileSettingsCard(
                      title: 'تغيير رقم الهاتف',
                      subtitle: phoneNumber,
                      showSubtitle:
                          phoneNumber != null && phoneNumber.isNotEmpty,
                      hasIcon: true,
                      iconAsset: AppAssets.profilePhoneNumberIcon,
                      onTap: () =>
                          context.pushNamed(RouteNames.profileChangePhone),
                    ),
                    const SizedBox(height: 8),
                    ProfileSettingsCard(
                      title: hasEmail
                          ? 'تغيير البريد الإلكتروني'
                          : 'تعيين البريد الإلكتروني',
                      subtitle: hasEmail
                          ? email
                          : 'لا يوجد بريد الكتروني حاليا',
                      showSubtitle: true,
                      hasIcon: true,
                      iconAsset: AppAssets.profileEmailIcon,
                      trailing: hasEmail
                          ? ProfileSettingsCardTrailing.arrow
                          : ProfileSettingsCardTrailing.add,
                      onTap: () => context.pushNamed(
                        RouteNames.profileSetEmail,
                        queryParameters: {'isChange': hasEmail.toString()},
                      ),
                    ),
                    const SizedBox(height: 30),
                    AppButton(
                      text: 'حذف الحساب',
                      type: AppButtonType.secondary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold16,
                      foregroundColor: AppColors.error500,
                      backgroundColor: AppColors.white,
                      borderColor: AppColors.error500,
                      onPressed: () => _showDeleteAccountDialog(context),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.roleLabel,
    this.imageUrl,
  });

  final String name;
  final String roleLabel;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        UserAvatar(imageUrl: imageUrl, size: _ProfileViewState._profileImageSize),
        const SizedBox(height: 12),
        Text(
          name,
          textAlign: TextAlign.center,
          style: AppTextStyles.arabicBold18.copyWith(color: AppColors.gray950),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.accent100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            roleLabel,
            style: AppTextStyles.arabicRegular12.copyWith(
              color: AppColors.accent500,
            ),
          ),
        ),
      ],
    );
  }
}
