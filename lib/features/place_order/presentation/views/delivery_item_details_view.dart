import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/widgets/delivery_item_details_form.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DeliveryItemDetailsView extends StatelessWidget {
  const DeliveryItemDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'معلومات الأغراض',
          backgroundColor: AppColors.white,
          onBackPressed: () => context.pop(),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
          children: const [
            DeliveryItemDetailsForm(),
            SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
