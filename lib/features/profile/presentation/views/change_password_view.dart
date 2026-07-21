import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/password_text_field.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_password/change_password_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/change_password/change_password_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({super.key});

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  late final TextEditingController _currentPasswordController;
  late final TextEditingController _newPasswordController;
  late final TextEditingController _confirmPasswordController;

  var _isCurrentPasswordVisible = false;
  var _isNewPasswordVisible = false;
  var _isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _currentPasswordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'تغيير كلمة المرور',
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.status == ChangePasswordStatus.failure &&
                  state.errorMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
              }

              if (state.status == ChangePasswordStatus.success) {
                AppSnackbar.show(
                  context,
                  text: 'تم تغيير كلمة المرور بنجاح',
                  type: AppSnackbarType.success,
                );
                context.pop();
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
                      title: 'تغيير كلمة المرور 📱',
                      subtitle:
                          'يرجى إدخال كلمة المرور الحالية، ثم كتابة وتأكيد كلمتك الجديدة لتحديث حسابك.',
                    ),
                    const SizedBox(height: 28),
                    PasswordTextField(
                      controller: _currentPasswordController,
                      isVisible: _isCurrentPasswordVisible,
                      hintText: 'كلمة المرور الحالية',
                      width: double.infinity,
                      onVisibilityToggle: () => setState(
                        () => _isCurrentPasswordVisible =
                            !_isCurrentPasswordVisible,
                      ),
                    ),
                    const SizedBox(height: 16),
                    PasswordTextField(
                      controller: _newPasswordController,
                      isVisible: _isNewPasswordVisible,
                      hintText: 'كلمة المرور الجديدة',
                      width: double.infinity,
                      onVisibilityToggle: () => setState(
                        () => _isNewPasswordVisible = !_isNewPasswordVisible,
                      ),
                    ),
                    const SizedBox(height: 16),
                    PasswordTextField(
                      controller: _confirmPasswordController,
                      isVisible: _isConfirmPasswordVisible,
                      hintText: 'تأكيد كلمة المرور الجديدة',
                      width: double.infinity,
                      onVisibilityToggle: () => setState(
                        () => _isConfirmPasswordVisible =
                            !_isConfirmPasswordVisible,
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      text: 'تأكيد',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: state.isLoading
                          ? null
                          : () => context.read<ChangePasswordCubit>().submit(
                                currentPassword: _currentPasswordController.text,
                                newPassword: _newPasswordController.text,
                                confirmPassword: _confirmPasswordController.text,
                              ),
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      text: 'نسيت كلمة المرور؟',
                      type: AppButtonType.tertiary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      foregroundColor: AppColors.primary600,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: state.isLoading
                          ? null
                          : () => context.pushNamed(
                                RouteNames.profileForgetPassword,
                              ),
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
