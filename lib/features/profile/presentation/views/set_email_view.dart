import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/set_email/set_email_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/set_email/set_email_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SetEmailView extends StatefulWidget {
  const SetEmailView({super.key, this.isChangeMode = false});

  final bool isChangeMode;

  @override
  State<SetEmailView> createState() => _SetEmailViewState();
}

class _SetEmailViewState extends State<SetEmailView> {
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appBarTitle = widget.isChangeMode
        ? 'تغيير البريد الإلكتروني'
        : 'تعيين بريد إلكتروني';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: appBarTitle,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: BlocConsumer<SetEmailCubit, SetEmailState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.status == SetEmailStatus.failure &&
                  state.errorMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
              }

              if (state.status == SetEmailStatus.success) {
                final cubit = context.read<SetEmailCubit>();
                context.pushNamed(
                  RouteNames.profileSetEmailOtp,
                  queryParameters: {
                    'isChange': widget.isChangeMode.toString(),
                  },
                );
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
                    AppTitleSubtitle(
                      title: widget.isChangeMode
                          ? 'بريدك الجديد ✉️'
                          : 'أضف إيميلك ✉️',
                      subtitle: widget.isChangeMode
                          ? 'أدخل بريدك الإلكتروني الجديد لتصلك عليه فواتير شحناتك وتحديثات حسابك.'
                          : 'أدخل بريدك الإلكتروني هلق لتصلك عليه فواتير شحناتك، ملخص حسابك، وتحديثات عروضنا فوراً.',
                    ),
                    const SizedBox(height: 28),
                    AppTextField(
                      controller: _emailController,
                      showLabel: false,
                      showSupportingText: false,
                      hintText: 'البريد الإلكتروني',
                      width: double.infinity,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (value) =>
                          context.read<SetEmailCubit>().emailChanged(value),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      text: 'كمّل',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: state.isLoading || state.email.trim().isEmpty
                          ? null
                          : () => context.read<SetEmailCubit>().sendOtp(),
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
