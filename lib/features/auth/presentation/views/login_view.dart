import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/login/login_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/login/login_state.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/password_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  late final TextEditingController _identifierController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _identifierController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: const AppBarLogoOnly(),
        body: SafeArea(
          child: BlocConsumer<LoginCubit, LoginState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.status == LoginStatus.failure &&
                  state.errorMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.warning,
                );
              }
              if (state.status == LoginStatus.success) {
                context.goNamed(RouteNames.home);
              }
            },
            builder: (context, state) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 24),
                    const AppTitleSubtitle(
                      title: 'أهلاً بعودتك 👋',
                      subtitle:
                          'سجل دخولك ببريدك الإلكتروني أو رقم الهاتف وكلمة المرور، وكمل طلباتك بكل سهولة.',
                    ),
                    const SizedBox(height: 28),
                    AppTextField(
                      controller: _identifierController,
                      showLabel: false,
                      showSupportingText: false,
                      hintText: 'البريد الإلكتروني أو رقم الهاتف',
                      onChanged: context.read<LoginCubit>().identifierChanged,
                    ),
                    const SizedBox(height: 16),
                    PasswordTextField(
                      controller: _passwordController,
                      isVisible: state.isPasswordVisible,
                      onVisibilityToggle: context
                          .read<LoginCubit>()
                          .togglePasswordVisibility,
                      onChanged: context.read<LoginCubit>().passwordChanged,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () =>
                            context.pushNamed(RouteNames.forgetPassword),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'هل نسيت كلمة السر؟',
                          style: AppTextStyles.arabicRegular12.copyWith(
                            color: AppColors.primary500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      text: 'تسجيل الدخول',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: state.isLoading
                          ? null
                          : context.read<LoginCubit>().submitLogin,
                    ),
                    const SizedBox(height: 16),
                    AuthFooterLink(
                      prefix: 'ليس لديك حساب من قبل؟',
                      actionText: 'أنشئ حساب',
                      onActionTap: () => context.pushNamed(RouteNames.signUp),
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
