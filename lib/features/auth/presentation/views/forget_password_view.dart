import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_phone_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password/forget_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/forget_password/forget_password_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class ForgetPasswordView extends StatefulWidget {
  const ForgetPasswordView({super.key});

  @override
  State<ForgetPasswordView> createState() => _ForgetPasswordViewState();
}

class _ForgetPasswordViewState extends State<ForgetPasswordView> {
  late final TextEditingController _phoneController;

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

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: const AppBarLogoBack(),
        body: SafeArea(
          child: BlocBuilder<ForgetPasswordCubit, ForgetPasswordState>(
            builder: (context, state) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),
                    const AppTitleSubtitle(
                      title: 'ما بتتذكر كلمة المرور؟',
                      subtitle:
                          'أدخل رقم هاتفك، ورح نساعدك ترجع تدخل لحسابك.',
                    ),
                    const SizedBox(height: 28),
                    AppPhoneTextField(
                      controller: _phoneController,
                      showLabel: false,
                      showSupportingText: false,
                      countryCode: state.countryCode,
                      countryFlag: SvgPicture.asset(
                        AppAssets.flagIcon,
                        width: 20,
                        height: 14,
                      ),
                      onChanged: context
                          .read<ForgetPasswordCubit>()
                          .phoneNumberChanged,
                    ),
                    if (state.errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        state.errorMessage!,
                        textAlign: TextAlign.right,
                        style: AppTextStyles.arabicRegular12.copyWith(
                          color: AppColors.error500,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    AppButton(
                      text: 'كمّل',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: state.isLoading
                          ? null
                          : () {
                              context
                                  .read<ForgetPasswordCubit>()
                                  .submitPhone();
                              context.pushNamed(
                                RouteNames.forgetPasswordOtp,
                                queryParameters: {
                                  'countryCode': state.countryCode,
                                  'phoneNumber': state.phoneNumber,
                                },
                              );
                            },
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
