import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_checkbox.dart';
import 'package:al_tayer_customer_app/core/widgets/app_phone_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_privacy_policy_dialog.dart';
import 'package:al_tayer_customer_app/core/utils/phone_number_utils.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up/sign_up_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up/sign_up_state.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  late final TextEditingController _phoneController;
  late final TapGestureRecognizer _termsRecognizer;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _termsRecognizer = TapGestureRecognizer()..onTap = _openPrivacyPolicy;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _termsRecognizer.dispose();
    super.dispose();
  }

  void _openPrivacyPolicy() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AppPrivacyPolicyDialog(
        onAgree: () => context.read<SignUpCubit>().termsAcceptedChanged(true),
      ),
    );
  }

  void _openConfirmPhoneDialog(SignUpState state) {
    final cubit = context.read<SignUpCubit>();
    if (!cubit.validateInputs()) {
      return;
    }

    CustomDialog.show(
      context: context,
      title: 'هل هذا الرقم صحيح؟',
      contentSpacing: 12,
      content: Align(
        alignment: Alignment.centerRight,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            PhoneNumberUtils.formatForDisplay(
              countryCode: state.countryCode,
              phoneNumber: state.phoneNumber,
            ),
            textAlign: TextAlign.right,
            style: AppTextStyles.arabicBold18.copyWith(
              color: AppColors.primary500,
            ),
          ),
        ),
      ),
      primaryButtonText: 'نعم',
      secondaryButtonText: 'تعديل',
      onPrimaryPressed: cubit.sendOtp,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: const AppBarLogoBack(),
        body: SafeArea(
          child: BlocConsumer<SignUpCubit, SignUpState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.status == SignUpStatus.failure &&
                  state.errorMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
              }
              if (state.status == SignUpStatus.success) {
                final cubit = context.read<SignUpCubit>();
                context.pushNamed(
                  RouteNames.signUpOtp,
                  queryParameters: {
                    'countryCode': state.countryCode,
                    'phoneNumber': cubit.fullPhoneNumber,
                  },
                );
                cubit.resetStatus();
              }
            },
            builder: (context, state) {
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 32),
                          const AppTitleSubtitle(
                            title: 'خلينا نبلّش 🚚',
                            subtitle:
                                'أدخل رقم هاتفك لتنشئ حسابك الجديد بخطوات بسيطة.',
                          ),
                          const SizedBox(height: 28),
                          AppPhoneTextField(
                            controller: _phoneController,
                            showLabel: false,
                            showSupportingText: true,
                            countryCode: state.countryCode,
                            countryFlag: SvgPicture.asset(
                              AppAssets.flagIcon,
                              width: 20,
                              height: 14,
                            ),
                            supportingText:
                                'راح توصلك رسالة sms فيها رمز التحقق',
                            onChanged: context
                                .read<SignUpCubit>()
                                .phoneNumberChanged,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              AppCheckbox(
                                value: state.termsAccepted,
                                onChanged: context
                                    .read<SignUpCubit>()
                                    .termsAcceptedChanged,
                              ),
                              Expanded(
                                child: RichText(
                                  textAlign: TextAlign.right,
                                  text: TextSpan(
                                    style: AppTextStyles.arabicRegular14
                                        .copyWith(color: AppColors.gray500),
                                    children: [
                                      const TextSpan(text: 'أوافق على '),
                                      TextSpan(
                                        text: 'شروط الاستخدام',
                                        style: AppTextStyles.arabicBold16
                                            .copyWith(
                                              color: AppColors.primary800,
                                            ),
                                        recognizer: _termsRecognizer,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          AppButton(
                            text: 'إنشاء حساب',
                            type: AppButtonType.primary,
                            size: AppButtonSize.large,
                            isExpanded: true,
                            textStyle: AppTextStyles.arabicBold18,
                            onPressed: state.isLoading
                                ? null
                                : () => _openConfirmPhoneDialog(state),
                          ),
                          const SizedBox(height: 16),
                          AuthFooterLink(
                            prefix: 'لديك حساب من قبل؟',
                            actionText: 'سجل دخول الآن',
                            onActionTap: () =>
                                context.goNamed(RouteNames.login),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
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
