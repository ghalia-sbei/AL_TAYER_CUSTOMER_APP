import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/terms_of_use_content.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TermsOfUseView extends StatelessWidget {
  const TermsOfUseView({super.key});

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
        body: const SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: TermsOfUseContent(showAgreementHeader: true),
          ),
        ),
      ),
    );
  }
}
