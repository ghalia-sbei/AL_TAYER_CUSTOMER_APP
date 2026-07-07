import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/create_password/create_password_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/create_password/create_password_state.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/password_instructions_box.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/password_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CreatePasswordView extends StatefulWidget {
  const CreatePasswordView({super.key});

  @override
  State<CreatePasswordView> createState() => _CreatePasswordViewState();
}

class _CreatePasswordViewState extends State<CreatePasswordView> {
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
          child: BlocConsumer<CreatePasswordCubit, CreatePasswordState>(
            listenWhen: (previous, current) =>
                previous.status != current.status,
            listener: (context, state) {
              if (state.status == CreatePasswordStatus.success) {
                context.goNamed(RouteNames.home);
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
                      title: 'الأمان أولاً 🔒',
                      subtitle:
                          'اختر كلمة مرور قوية لحماية حسابك، وتأكد إنها ما بتتكرر بأي مكان ثاني.',
                    ),
                    const SizedBox(height: 28),
                    PasswordTextField(
                      controller: _passwordController,
                      isVisible: state.isPasswordVisible,
                      width: double.infinity,
                      onVisibilityToggle: context
                          .read<CreatePasswordCubit>()
                          .togglePasswordVisibility,
                      onChanged:
                          context.read<CreatePasswordCubit>().passwordChanged,
                    ),
                    const SizedBox(height: 16),
                    PasswordTextField(
                      controller: _confirmPasswordController,
                      isVisible: state.isConfirmPasswordVisible,
                      hintText: 'تأكيد كلمة المرور',
                      width: double.infinity,
                      onVisibilityToggle: context
                          .read<CreatePasswordCubit>()
                          .toggleConfirmPasswordVisibility,
                      onChanged: context
                          .read<CreatePasswordCubit>()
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
                              .read<CreatePasswordCubit>()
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
