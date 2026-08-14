import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_otp_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password_otp/forget_password_otp_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password_otp/forget_password_otp_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfileForgetPasswordOtpView extends StatelessWidget {
  const ProfileForgetPasswordOtpView({super.key});

  String _formatResendTimer(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }

  Future<void> _showCancelDialog(BuildContext context) async {
    await CustomDialog.show(
      context: context,
      title: 'بدك ترجع؟ 🧐',
      subtitle:
          'إذا طلعت هلأ رح تلغى العملية ورح تحتاج ترجع تطلب رمز تحقق (OTP) جديد لتغيير كلمة المرور.',
      primaryButtonText: 'كمّل',
      secondaryButtonText: 'تراجع وإلغاء',
      onPrimaryPressed: () {},
      onSecondaryPressed: () {
        if (!context.mounted) {
          return;
        }
        context.goNamed(RouteNames.profileForgetPassword);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            return;
          }
          _showCancelDialog(context);
        },
        child: Scaffold(
          backgroundColor: AppColors.gray100,
          appBar: AppBarTitleBack(
            title: 'نسيت كلمة المرور',
            onBackPressed: () => _showCancelDialog(context),
          ),
          body: SafeArea(
            child: BlocConsumer<ForgetPasswordOtpCubit, ForgetPasswordOtpState>(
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

                if (state.status == ForgetPasswordOtpStatus.success) {
                  final cubit = context.read<ForgetPasswordOtpCubit>();
                  context.pushNamed(RouteNames.profileCreatePassword);
                  cubit.resetStatus();
                }
              },
              builder: (context, state) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      const AppTitleSubtitle(
                        title: 'ثواني وبتجهز ⚡',
                        subtitle:
                            'أدخل رمز التحقق المكون من 6 أرقام والذي وصلك هلق برسالة نصية على رقمك.',
                      ),
                      const SizedBox(height: 32),
                      AppOtpField(
                        key: ValueKey(state.otpResetVersion),
                        enabled: !state.isLoading,
                        onChanged: context
                            .read<ForgetPasswordOtpCubit>()
                            .otpChanged,
                      ),
                      const SizedBox(height: 40),
                      AppButton(
                        text: 'تحقق',
                        type: AppButtonType.primary,
                        size: AppButtonSize.large,
                        isExpanded: true,
                        textStyle: AppTextStyles.arabicBold18,
                        onPressed: state.isLoading ||
                                state.otp.trim().length != 6
                            ? null
                            : () => context
                                .read<ForgetPasswordOtpCubit>()
                                .verifyOtp(),
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.center,
                        child: GestureDetector(
                          onTap: state.canResend && !state.isLoading
                              ? () => context
                                  .read<ForgetPasswordOtpCubit>()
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
      ),
    );
  }
}
