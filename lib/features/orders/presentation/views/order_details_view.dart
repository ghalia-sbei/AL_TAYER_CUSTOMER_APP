import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/features/home/presentation/widgets/points_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/cancellation_info_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/driver_preferences_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/main_order_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/invoice_dialog.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/more_details_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/my_order_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/order_details_bottom_bar.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/order_driver_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/payment_info_card.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/vehicle_services_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OrderDetailsArgs {
  const OrderDetailsArgs({
    this.isPriority = false,
    this.statusTag = OrderStatusTag.scheduled,
    this.orderId = '348R0YUFN',
    this.dateLabel = '12/07/2026',
    this.timeLabel = '02:00 PM',
  });

  final bool isPriority;
  final OrderStatusTag statusTag;
  final String orderId;
  final String dateLabel;
  final String timeLabel;
}

class OrderDetailsView extends StatelessWidget {
  const OrderDetailsView({super.key, this.args = const OrderDetailsArgs()});

  final OrderDetailsArgs args;

  bool get _isOngoing => args.statusTag == OrderStatusTag.ongoing;
  bool get _isCompleted => args.statusTag == OrderStatusTag.completed;
  bool get _isCancelled => args.statusTag == OrderStatusTag.cancelled;
  bool get _showDriverCard => _isOngoing || _isCompleted;
  bool get _showSnackbar => !_isCompleted && !_isCancelled;

  static const _photoPlaceholders = [
    'assets/illustrations/onboarding1.png',
    'assets/illustrations/onboarding2.png',
    'assets/illustrations/onboarding3.png',
    'assets/illustrations/onboarding1.png',
    'assets/illustrations/onboarding2.png',
    'assets/illustrations/onboarding3.png',
  ];

  static const _stops = [
    PointsCardStop(
      title: 'البناء البدين، شارع الثورة، دمشق',
      subtitle: 'شقة رقم 2 - طابق 9 - 099 999 9999 - عبدالله ادريس',
      iconAsset: AppAssets.pointsPickUpIcon,
    ),
    PointsCardStop(
      title: 'برج الاتصالات، دمشق',
      subtitle: 'شقة رقم 15 طابق 4 - 099 999 9999 - عبدالله ادريس',
      iconAsset: AppAssets.pointsMidStopIcon,
    ),
    PointsCardStop(
      title: 'مدينة الشباب، كفرسوسة، دمشق',
      subtitle: '099 999 9999',
      iconAsset: AppAssets.pointsDropOffIcon,
      showCollectCash: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleIconBack(
          title: 'تفاصيل الطلب',
          leadingAssetPath: AppBarIcons.cancel,
          leadingColorize: false,
          onLeadingPressed: () => context.pop(),
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              if (_showSnackbar) ...[
                const AppSnackbar(
                  text:
                      'النظام عم يعالج طلبك هلق، فيك تضغط على "تتبع الطلب" لتشوف كل الخطوات الجاية مباشرة.',
                  type: AppSnackbarType.defaultType,
                  showDismiss: false,
                ),
                const SizedBox(height: 16),
              ],
              if (_isCancelled) ...[
                const SizedBox(height: 12),
                const CancellationInfoCard(),
                const SizedBox(height: 16),
              ],
              MainOrderCard(
                type: args.isPriority
                    ? MainOrderCardType.priority
                    : MainOrderCardType.defaultType,
                statusTag: args.statusTag,
                orderId: args.orderId,
                dateLabel: args.dateLabel,
                timeLabel: args.timeLabel,
                stops: _stops,
              ),
              if (_showDriverCard) ...[
                const SizedBox(height: 12),
                OrderDriverCard(
                  action: _isCompleted
                      ? OrderDriverCardAction.bookmark
                      : OrderDriverCardAction.call,
                  onCallPressed: () {},
                  onBookmarkPressed: () {},
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'صور الأغراض',
                style: AppTextStyles.arabicBold22.copyWith(
                  color: AppColors.gray950,
                ),
              ),
              const SizedBox(height: 12),
              _ItemPhotosSection(photoAssets: _photoPlaceholders),
              const SizedBox(height: 20),
              Text(
                'المركبة و الخدمات الإضافية',
                style: AppTextStyles.arabicBold22.copyWith(
                  color: AppColors.gray950,
                ),
              ),
              const SizedBox(height: 12),
              const VehicleServicesCard(),
              const SizedBox(height: 20),
              Text(
                'تفضيلات السائقين',
                style: AppTextStyles.arabicBold22.copyWith(
                  color: AppColors.gray950,
                ),
              ),
              const SizedBox(height: 12),
              const DriverPreferencesCard(
                notes: 'اتصل بالرقم هاد قبل التحميل 999 999 9999 963+',
              ),
              const SizedBox(height: 20),
              Text(
                'مزيد من التفاصيل',
                style: AppTextStyles.arabicBold22.copyWith(
                  color: AppColors.gray950,
                ),
              ),
              const SizedBox(height: 12),
              const MoreDetailsCard(),
              const SizedBox(height: 20),
              Text(
                'معلومات الدفع',
                style: AppTextStyles.arabicBold22.copyWith(
                  color: AppColors.gray950,
                ),
              ),
              const SizedBox(height: 12),
              PaymentInfoCard(
                state: _isCompleted
                    ? PaymentInfoCardState.invoice
                    : PaymentInfoCardState.wallet,
                onInvoicePressed: _isCompleted
                    ? () => InvoiceDialog.show(context: context)
                    : null,
              ),
            ],
          ),
        ),
        bottomNavigationBar: OrderDetailsBottomBar(
          variant: _isCancelled
              ? OrderDetailsBottomBarVariant.cancelled
              : _isCompleted
              ? OrderDetailsBottomBarVariant.completed
              : OrderDetailsBottomBarVariant.active,
          onPrimaryPressed: () {},
          onSecondaryPressed: () {},
        ),
      ),
    );
  }
}

class _ItemPhotosSection extends StatelessWidget {
  const _ItemPhotosSection({required this.photoAssets});

  final List<String> photoAssets;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: photoAssets.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1,
        ),
        itemBuilder: (context, index) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(photoAssets[index], fit: BoxFit.cover),
          );
        },
      ),
    );
  }
}
