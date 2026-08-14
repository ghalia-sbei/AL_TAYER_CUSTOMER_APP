import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_otp_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/otp_verification/otp_verification_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/otp_verification/otp_verification_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class OtpVerificationView extends StatelessWidget {
  const OtpVerificationView({super.key, this.nextRouteName});

  final String? nextRouteName;

  String _formatResendTimer(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: const AppBarLogoBack(),
        body: SafeArea(
          child: BlocConsumer<OtpVerificationCubit, OtpVerificationState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.errorMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
              }
              if (state.status == OtpVerificationStatus.success) {
                context.pushNamed(nextRouteName ?? RouteNames.signUpProfile);
              }
            },
            builder: (context, state) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),
                    const AppTitleSubtitle(
                      title: 'ما ضل كتير ✨',
                      subtitle:
                          'أدخل رمز التحقق المكون من 6 أرقام واللي بعثنالك ياه على رقمك.',
                    ),
                    const SizedBox(height: 32),
                    AppOtpField(
                      key: ValueKey(state.otpResetVersion),
                      enabled: !state.isLoading,
                      onChanged: context
                          .read<OtpVerificationCubit>()
                          .otpChanged,
                    ),
                    const SizedBox(height: 40),
                    AppButton(
                      text: 'تحقّق',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: state.isLoading || !state.isOtpComplete
                          ? null
                          : () => context
                                .read<OtpVerificationCubit>()
                                .verifyOtp(),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.center,
                      child: GestureDetector(
                        onTap: state.canResend && !state.isLoading
                            ? () => context
                                  .read<OtpVerificationCubit>()
                                  .resendOtp()
                            : null,
                        child: Text(
                          state.canResend
                              ? 'إعادة الإرسال'
                              : 'إعادة الإرسال: ${_formatResendTimer(state.resendSecondsRemaining)}',
                          style: AppTextStyles.arabicRegular14.copyWith(
                            color: state.canResend
                                ? AppColors.primary500
                                : AppColors.gray400,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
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
