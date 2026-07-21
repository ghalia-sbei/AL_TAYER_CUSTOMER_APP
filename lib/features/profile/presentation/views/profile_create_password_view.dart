import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/reset_password/reset_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/reset_password/reset_password_state.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/password_instructions_box.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/password_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ProfileCreatePasswordView extends StatefulWidget {
  const ProfileCreatePasswordView({super.key});

  @override
  State<ProfileCreatePasswordView> createState() =>
      _ProfileCreatePasswordViewState();
}

class _ProfileCreatePasswordViewState extends State<ProfileCreatePasswordView> {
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

  Future<void> _showCancelDialog() async {
    await CustomDialog.show(
      context: context,
      title: 'بدك ترجع؟ 🤔',
      subtitle:
          'إذا طلعت هلق رح تلغي العملية، ورح تحتاج ترجع تطلب رمز تحقق (OTP) جديد لتغير كلمة المرور.',
      primaryButtonText: 'كمل',
      secondaryButtonText: 'تراجع و إلغاء',
      onPrimaryPressed: () {},
      onSecondaryPressed: () {
        if (!mounted) {
          return;
        }
        context.goNamed(RouteNames.profileChangePassword);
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
          _showCancelDialog();
        },
        child: Scaffold(
          backgroundColor: AppColors.gray100,
          appBar: AppBarTitleBack(
            title: 'تغيير كلمة المرور',
            onBackPressed: _showCancelDialog,
          ),
          body: SafeArea(
            child: BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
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

                if (state.status == ResetPasswordStatus.success) {
                  AppSnackbar.show(
                    context,
                    text: 'تم تغيير كلمة المرور بنجاح',
                    type: AppSnackbarType.success,
                  );
                  context.goNamed(RouteNames.profileChangePassword);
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
                        title: 'كلمة مرور جديدة 🔐',
                        subtitle:
                            'أدخل كلمة المرور الجديدة ثم أعدها لاستعادة الوصول إلى حسابك.',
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
                        onChanged: context
                            .read<ResetPasswordCubit>()
                            .passwordChanged,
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
      ),
    );
  }
}
