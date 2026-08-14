import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/terms_of_use_content.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/view_models/terms_of_use/terms_of_use_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TermsOfUseView extends StatefulWidget {
  const TermsOfUseView({super.key});

  @override
  State<TermsOfUseView> createState() => _TermsOfUseViewState();
}

class _TermsOfUseViewState extends State<TermsOfUseView> {
  @override
  void initState() {
    super.initState();
    context.read<TermsOfUseCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'شروط الاستخدام',
          backgroundColor: AppColors.white,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: BlocBuilder<TermsOfUseCubit, TermsOfUseState>(
            builder: (context, state) {
              if (state.isLoading && state.terms == null) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.status == TermsOfUseStatus.failure &&
                  state.terms == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.errorMessage ?? 'تعذر تحميل الشروط',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.arabicRegular14.copyWith(
                            color: AppColors.gray700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppButton(
                          text: 'إعادة المحاولة',
                          type: AppButtonType.primary,
                          size: AppButtonSize.large,
                          isExpanded: false,
                          onPressed: () =>
                              context.read<TermsOfUseCubit>().load(),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final terms = state.terms;
              if (terms == null || terms.isEmpty) {
                return Center(
                  child: Text(
                    'لا توجد شروط متاحة حالياً',
                    style: AppTextStyles.arabicRegular14.copyWith(
                      color: AppColors.gray500,
                    ),
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: TermsOfUseContent(
                  sections: terms.sections,
                  showAgreementHeader: true,
                  acceptedAtLabel: terms.acceptedAtLabel,
                  version: terms.version,
                  updatedAtLabel: terms.updatedAtLabel,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
