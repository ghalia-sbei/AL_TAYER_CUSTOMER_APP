import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/view_models/faqs/faqs_cubit.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/widgets/faq_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class FaqsView extends StatefulWidget {
  const FaqsView({super.key});

  @override
  State<FaqsView> createState() => _FaqsViewState();
}

class _FaqsViewState extends State<FaqsView> {
  int? _expandedIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<FaqsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'الأسئلة الشائعة',
          backgroundColor: AppColors.white,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: BlocBuilder<FaqsCubit, FaqsState>(
            builder: (context, state) {
              if (state.isLoading && state.faqs.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.status == FaqsStatus.failure && state.faqs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.errorMessage ?? 'تعذر تحميل الأسئلة',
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
                          onPressed: () => context.read<FaqsCubit>().load(),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state.isEmpty) {
                return const Center(
                  child: EmptyComponent(
                    iconAsset: AppAssets.emptyNotificationsIcon,
                    text: 'ما في أسئلة حالياً',
                    text2: 'رح تظهر الأسئلة الشائعة هون أول ما تتوفر.',
                    button: false,
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                itemCount: state.faqs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final faq = state.faqs[index];
                  return FaqCard(
                    question: faq.question,
                    answer: faq.answer,
                    isExpanded: _expandedIndex == index,
                    onTap: () {
                      setState(() {
                        _expandedIndex =
                            _expandedIndex == index ? null : index;
                      });
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
