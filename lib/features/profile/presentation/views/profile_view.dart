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
import 'package:al_tayer_customer_app/features/profile/data/models/requests/email_send_otp_request_model.dart';
import 'package:al_tayer_customer_app/features/profile/data/repositories/profile_repository.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/customer_profile_service.dart';
import 'package:al_tayer_customer_app/features/profile/data/services/set_email_session_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key, this.successSnackbarMessage});

  /// Shown once after returning from a successful profile update.
  final String? successSnackbarMessage;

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
    final message = widget.successSnackbarMessage?.trim();
    if (message != null && message.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        AppSnackbar.show(context, text: message, type: AppSnackbarType.success);
      });
    }
  }

  Future<void> _openPersonalInfo() async {
    await context.pushNamed(RouteNames.profilePersonalInfo);
    if (!mounted) {
      return;
    }
    await _loadProfile(force: true);
  }

  Future<void> _loadProfile({bool force = false}) async {
    final result = await _customerProfileService.ensureProfileLoaded(
      force: force,
    );
    if (!mounted) {
      return;
    }

    // Avoid replacing a success snackbar with a load error right after update.
    result.fold((failure) {
      if (!force) {
        AppSnackbar.showFailure(context, failure);
      }
    }, (_) {});
  }

  Future<void> _openChangePassword() async {
    await context.pushNamed(RouteNames.profileChangePassword);
    if (!mounted) {
      return;
    }
    await _loadProfile(force: true);
  }

  Future<void> _openEmailSettings({
    required bool hasEmail,
    required bool isEmailUnverified,
    String? email,
  }) async {
    if (isEmailUnverified && email != null && email.trim().isNotEmpty) {
      final trimmedEmail = email.trim();
      getIt<SetEmailSessionService>().saveEmail(trimmedEmail);

      final result = await getIt<ProfileRepository>().sendEmailOtp(
        EmailSendOtpRequestModel(email: trimmedEmail),
      );
      if (!mounted) {
        return;
      }

      result.fold(
        (failure) => AppSnackbar.showFailure(context, failure),
        (_) => context.pushNamed(
          RouteNames.profileSetEmailOtp,
          queryParameters: const {
            'isChange': 'false',
            'verifyExisting': 'true',
          },
        ),
      );
      return;
    }

    await context.pushNamed(
      RouteNames.profileSetEmail,
      queryParameters: {'isChange': hasEmail.toString()},
    );
    if (!mounted) {
      return;
    }
    await _loadProfile(force: true);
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
        appBar: AppBarTitleBack(
          title: 'الملف الشخصي',
          onBackPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.goNamed(RouteNames.home);
            }
          },
        ),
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
              final hasEmail = user?.hasEmail == true;
              final isEmailUnverified =
                  user?.showEmailUnverifiedWarning == true;
              final profileLastUpdated = user?.profileLastUpdatedDisplay;
              final passwordLastUpdated = user?.passwordLastUpdatedDisplay;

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
                      subtitle: profileLastUpdated,
                      showSubtitle: profileLastUpdated != null,
                      hasIcon: true,
                      iconAsset: AppAssets.profilePersonalInfoIcon,
                      onTap: _openPersonalInfo,
                    ),
                    const SizedBox(height: 8),
                    ProfileSettingsCard(
                      title: 'تغيير كلمة المرور',
                      subtitle: passwordLastUpdated,
                      showSubtitle: passwordLastUpdated != null,
                      hasIcon: true,
                      iconAsset: AppAssets.profilePasswordIcon,
                      onTap: _openChangePassword,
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
                      title: isEmailUnverified
                          ? 'بريد مو مؤكد'
                          : hasEmail
                          ? 'تغيير البريد الإلكتروني'
                          : 'تعيين البريد الإلكتروني',
                      subtitle: hasEmail
                          ? email
                          : 'لا يوجد بريد الكتروني حاليا',
                      showSubtitle: true,
                      hasIcon: true,
                      iconAsset: AppAssets.profileEmailIcon,
                      trailing: isEmailUnverified
                          ? ProfileSettingsCardTrailing.warning
                          : hasEmail
                          ? ProfileSettingsCardTrailing.arrow
                          : ProfileSettingsCardTrailing.add,
                      onTap: () => _openEmailSettings(
                        hasEmail: hasEmail,
                        isEmailUnverified: isEmailUnverified,
                        email: email,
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
        UserAvatar(
          imageUrl: imageUrl,
          size: _ProfileViewState._profileImageSize,
        ),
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
