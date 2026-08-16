import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/features/home/presentation/models/home_args.dart';
import 'package:al_tayer_customer_app/features/place_order/presentation/view_models/place_order/place_order_cubit.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/tracking_order_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class ReceivedOrderView extends StatelessWidget {
  const ReceivedOrderView({super.key});

  static const _steps = [
    (
      title: 'البحث عن سائق',
      subtitle:
          'بيتم بث الطلب لكل السائقين القريبين منك لبين ما يوافق أول سائق.',
      iconAsset: AppAssets.orderStatusSearchDriverIcon,
    ),
    (
      title: 'بالطريق للاستلام',
      subtitle:
          'بمجرد قبول الطلب، السائق بياخذ تفاصيلك وبيتوجه مباشرة لعندك ليحمل البضاعة.',
      iconAsset: AppAssets.orderStatusPickupIcon,
    ),
    (
      title: 'بالطريق للتسليم',
      subtitle:
          'بعد ما تكتمل مرحلة التحميل، السائق بينطلق فوراً باتجاه نقطة / نقاط التسليم.',
      iconAsset: AppAssets.orderStatusDeliveryIcon,
    ),
    (
      title: 'مكتمل',
      subtitle:
          'أول ما يوصل السائق ويسلّم الأمانة لأصحابها، بيقفل الطلب وبيثبت طلبك كمكتمل.',
      iconAsset: AppAssets.orderStatusSuccessIcon,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(0, 24, 0, 16),
                  child: Column(
                    children: [
                      const EmptyComponent(
                        iconAsset: AppAssets.emptyOrdersCompletedIcon,
                        text: 'تم استلام الطلب بنجاح',
                        text2:
                            'طلبك قيد المعالجة الآن في النظام، فيك تتابع حالة الشحنة مباشرة وتتبع الكابتن أول ما يقبل الرحلة.',
                        button: false,
                      ),
                      const SizedBox(height: 26),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primary500),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    size: 16,
                                    color: AppColors.primary500,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'كيف بيمشي طلبك؟',
                                      textAlign: TextAlign.right,
                                      style: AppTextStyles.arabicBold14
                                          .copyWith(
                                            color: AppColors.primary500,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              for (var i = 0; i < _steps.length; i++) ...[
                                if (i > 0) const SizedBox(height: 10),
                                _ProcessStepRow(
                                  title: _steps[i].title,
                                  subtitle: _steps[i].subtitle,
                                  iconAsset: _steps[i].iconAsset,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Column(
                  children: [
                    AppButton(
                      text: 'تتبع الطلب',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: () {
                        final created =
                            getIt<PlaceOrderCubit>().state.createdOrder;
                        context.pushNamed(
                          RouteNames.trackingOrder,
                          extra: TrackingOrderArgs(
                            orderId: created?.id,
                            status: TrackingOrderStatusX.fromApiStatus(
                              created?.status,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      text: 'العودة للرئيسية',
                      type: AppButtonType.tertiary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: () => context.goNamed(
                        RouteNames.home,
                        extra: const HomeArgs(showActiveOrder: true),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProcessStepRow extends StatelessWidget {
  const _ProcessStepRow({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
  });

  final String title;
  final String subtitle;
  final String iconAsset;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(iconAsset, width: 20, height: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.right,
                style: AppTextStyles.arabicRegular12.copyWith(
                  color: AppColors.primary950,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: TextAlign.right,
          style: AppTextStyles.arabicRegular10.copyWith(
            color: AppColors.gray700,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
