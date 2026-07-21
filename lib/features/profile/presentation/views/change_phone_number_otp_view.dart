import 'dart:async';

import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_otp_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_phone_otp/change_phone_otp_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_phone_otp/change_phone_otp_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ChangePhoneNumberOtpView extends StatefulWidget {
  const ChangePhoneNumberOtpView({super.key});

  @override
  State<ChangePhoneNumberOtpView> createState() =>
      _ChangePhoneNumberOtpViewState();
}

class _ChangePhoneNumberOtpViewState extends State<ChangePhoneNumberOtpView> {
  var _otp = '';

  Future<void> _showCancelDialog() async {
    await CustomDialog.show(
      context: context,
      title: 'بدك ترجع؟ 🧐',
      subtitle:
          'إذا طلعت هلأ رح تلغى العملية ورح تحتاج ترجع تطلب رمز تحقق (OTP) جديد لتغير رقم الهاتف.',
      primaryButtonText: 'كمّل',
      secondaryButtonText: 'تراجع وإلغاء',
      onPrimaryPressed: () {},
      onSecondaryPressed: () {
        if (!mounted) {
          return;
        }
        context.goNamed(RouteNames.profileChangePhone);
      },
    );
  }

  String _formatResendTimer(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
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
          _showCancelDialog();
        },
        child: Scaffold(
          backgroundColor: AppColors.gray100,
          appBar: AppBarTitleBack(
            title: 'تغيير رقم الهاتف',
            onBackPressed: _showCancelDialog,
          ),
          body: SafeArea(
            child: BlocConsumer<ChangePhoneOtpCubit, ChangePhoneOtpState>(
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

                if (state.status == ChangePhoneOtpStatus.success) {
                  AppSnackbar.show(
                    context,
                    text: 'تم تغيير رقم الهاتف بنجاح',
                    type: AppSnackbarType.success,
                  );
                  context.goNamed(RouteNames.profile);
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
                            'أدخل رمز التحقق المكون من 6 أرقام واللي وصلك برسالة على رقمك الجديد.',
                      ),
                      const SizedBox(height: 32),
                      AppOtpField(
                        key: ValueKey(state.otpResetVersion),
                        enabled: !state.isLoading,
                        onChanged: (value) => setState(() => _otp = value),
                      ),
                      const SizedBox(height: 40),
                      AppButton(
                        text: 'تأكيد',
                        type: AppButtonType.primary,
                        size: AppButtonSize.large,
                        isExpanded: true,
                        textStyle: AppTextStyles.arabicBold18,
                        onPressed: state.isLoading || _otp.trim().length != 6
                            ? null
                            : () {
                                context
                                    .read<ChangePhoneOtpCubit>()
                                    .otpChanged(_otp);
                                context
                                    .read<ChangePhoneOtpCubit>()
                                    .verifyOtp();
                              },
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.center,
                        child: GestureDetector(
                          onTap: state.canResend && !state.isLoading
                              ? () => context
                                  .read<ChangePhoneOtpCubit>()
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
