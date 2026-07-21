import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/utils/phone_number_utils.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_phone_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_phone/change_phone_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_phone/change_phone_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class ChangePhoneNumberView extends StatefulWidget {
  const ChangePhoneNumberView({super.key});

  @override
  State<ChangePhoneNumberView> createState() => _ChangePhoneNumberViewState();
}

class _ChangePhoneNumberViewState extends State<ChangePhoneNumberView> {
  static const String _countryCode = '+963';

  late final TextEditingController _phoneController;
  var _phoneNumber = '';

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _openConfirmDialog() {
    if (_phoneNumber.trim().isEmpty) {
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
              countryCode: _countryCode,
              phoneNumber: _phoneNumber.trim(),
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
      onPrimaryPressed: () {
        if (!mounted) {
          return;
        }
        context.read<ChangePhoneCubit>().sendOtp();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'تغيير رقم الهاتف',
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: BlocConsumer<ChangePhoneCubit, ChangePhoneState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.status == ChangePhoneStatus.failure &&
                  state.errorMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
              }

              if (state.status == ChangePhoneStatus.success) {
                final cubit = context.read<ChangePhoneCubit>();
                context.pushNamed(RouteNames.profileChangePhoneOtp);
                cubit.resetStatus();
              }
            },
            builder: (context, state) {
              return SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    const AppTitleSubtitle(
                      title: 'رقمك الجديد 📱',
                      subtitle:
                          'اكتب رقم هاتفك الجديد اللي بدك تعتمده، ورح يوصلك كود تأكيد بثواني.',
                    ),
                    const SizedBox(height: 28),
                    AppPhoneTextField(
                      controller: _phoneController,
                      showLabel: false,
                      showSupportingText: false,
                      countryCode: _countryCode,
                      countryFlag: SvgPicture.asset(
                        AppAssets.flagIcon,
                        width: 20,
                        height: 14,
                      ),
                      onChanged: (value) {
                        setState(() => _phoneNumber = value);
                        context.read<ChangePhoneCubit>().phoneNumberChanged(value);
                      },
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      text: 'كمّل',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: state.isLoading || _phoneNumber.trim().isEmpty
                          ? null
                          : _openConfirmDialog,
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
