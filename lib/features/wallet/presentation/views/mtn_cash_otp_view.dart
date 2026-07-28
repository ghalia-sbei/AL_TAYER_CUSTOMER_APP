import 'dart:async';

import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_otp_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/features/wallet/presentation/models/mtn_cash_pay_args.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MtnCashOtpView extends StatefulWidget {
  const MtnCashOtpView({super.key, required this.args});

  final MtnCashPayArgs args;

  @override
  State<MtnCashOtpView> createState() => _MtnCashOtpViewState();
}

class _MtnCashOtpViewState extends State<MtnCashOtpView> {
  static const _resendSeconds = 60;

  var _otp = '';
  var _otpResetVersion = 0;
  var _secondsLeft = _resendSeconds;
  Timer? _timer;

  bool get _canConfirm => _otp.length == 6;
  bool get _canResend => _secondsLeft <= 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
        return;
      }
      setState(() => _secondsLeft -= 1);
    });
  }

  String _formatTimer(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remaining = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remaining';
  }

  void _onResend() {
    if (!_canResend) return;
    setState(() {
      _otp = '';
      _otpResetVersion++;
    });
    _startTimer();
  }

  void _onConfirm() {
    if (!_canConfirm) return;
    context.goNamed(RouteNames.myWallet);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray50,
        appBar: AppBarMtnBack(
          backgroundColor: AppColors.gray50,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppTitleSubtitle(
                  title: 'أكد العملية',
                  subtitle:
                      'أدخل رمز التحقق المرسل إلى رقم MTN Cash لإتمام عملية الدفع',
                ),
                const SizedBox(height: 32),
                AppOtpField(
                  key: ValueKey(_otpResetVersion),
                  length: 6,
                  onChanged: (value) => setState(() => _otp = value),
                  onCompleted: (value) => setState(() => _otp = value),
                ),
                const SizedBox(height: 32),
                AppButton(
                  text: 'تأكيد',
                  type: AppButtonType.primary,
                  size: AppButtonSize.large,
                  isExpanded: true,
                  onPressed: _canConfirm ? _onConfirm : null,
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.center,
                  child: GestureDetector(
                    onTap: _canResend ? _onResend : null,
                    child: Text(
                      _canResend
                          ? 'إعادة الإرسال'
                          : 'إعادة الإرسال: ${_formatTimer(_secondsLeft)}',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.arabicRegular14.copyWith(
                        color: _canResend
                            ? AppColors.primary500
                            : AppColors.gray400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
