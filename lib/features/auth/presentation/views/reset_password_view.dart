import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/reset_password/reset_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/reset_password/reset_password_state.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/password_instructions_box.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/password_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key});

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
          child: BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
            listenWhen: (previous, current) =>
                previous.status != current.status,
            listener: (context, state) {
              if (state.status == ResetPasswordStatus.success) {
                context.goNamed(RouteNames.login);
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
                      title: 'كلمة مرور جديدة 🔐',
                      subtitle:
                          'أدخل كلمة المرور الجديدة ثم أكدها لتستعيد الوصول إلى حسابك.',
                    ),
                    const SizedBox(height: 28),
                    PasswordTextField(
                      controller: _passwordController,
                      isVisible: state.isPasswordVisible,
                      hintText: 'كلمة المرور الجديدة',
                      width: double.infinity,
                      onVisibilityToggle: context
                          .read<ResetPasswordCubit>()
                          .togglePasswordVisibility,
                      onChanged:
                          context.read<ResetPasswordCubit>().passwordChanged,
                    ),
                    const SizedBox(height: 16),
                    PasswordTextField(
                      controller: _confirmPasswordController,
                      isVisible: state.isConfirmPasswordVisible,
                      hintText: 'تأكيد كلمة المرور الجديدة',
                      width: double.infinity,
                      onVisibilityToggle: context
                          .read<ResetPasswordCubit>()
                          .toggleConfirmPasswordVisibility,
                      onChanged: context
                          .read<ResetPasswordCubit>()
                          .confirmPasswordChanged,
                    ),
                    const SizedBox(height: 16),
                    const PasswordInstructionsBox(),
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
                      text: 'تأكيد',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: state.isLoading
                          ? null
                          : () => context
                              .read<ResetPasswordCubit>()
                              .submitPassword(),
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
