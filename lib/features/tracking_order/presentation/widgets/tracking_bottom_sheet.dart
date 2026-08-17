import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/special_arrow_icon.dart';
import 'package:al_tayer_customer_app/core/widgets/text_box.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/order_driver_card.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/tracking_order_args.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/add_tip_container.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/order_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class TrackingBottomSheet extends StatelessWidget {
  const TrackingBottomSheet({
    super.key,
    required this.status,
    required this.mode,
    required this.onToggleMode,
    this.canceledReason = CanceledReason.userCanceled,
    this.pendingPickupPhase = PendingPickupPhase.onTheWay,
    this.driverName,
    this.driverAvatarUrl,
    this.driverVehicleLabel,
    this.driverRating,
    this.onEditOrder,
    this.onCancelOrder,
    this.onNeedHelp,
    this.onAddTip,
    this.onTipSelected,
    this.onCustomTipPressed,
    this.onRetry,
    this.onCallDriver,
    this.onBookmarkDriver,
    this.onRateDriver,
    this.onReorder,
    this.onOrderDetails,
  });

  final TrackingOrderStatus status;
  final TrackingSheetMode mode;
  final VoidCallback onToggleMode;
  final CanceledReason canceledReason;
  final PendingPickupPhase pendingPickupPhase;
  final String? driverName;
  final String? driverAvatarUrl;
  final String? driverVehicleLabel;
  final double? driverRating;
  final VoidCallback? onEditOrder;
  final VoidCallback? onCancelOrder;
  final VoidCallback? onNeedHelp;
  final VoidCallback? onAddTip;
  final ValueChanged<int>? onTipSelected;
  final VoidCallback? onCustomTipPressed;
  final VoidCallback? onRetry;
  final VoidCallback? onCallDriver;
  final VoidCallback? onBookmarkDriver;
  final VoidCallback? onRateDriver;
  final VoidCallback? onReorder;
  final VoidCallback? onOrderDetails;

  bool get _isUncollapsed => mode == TrackingSheetMode.uncollapsed;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: AppColors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 8, 24, 16 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: GestureDetector(
                onTap: onToggleMode,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: SvgPicture.asset(
                    _isUncollapsed
                        ? AppAssets.timeSheetArrowDownIcon
                        : AppAssets.timeSheetArrowUpIcon,
                    width: 16,
                    height: 16,
                    colorFilter: const ColorFilter.mode(
                      AppColors.primary500,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
            ..._leadingExtras(),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: _isUncollapsed
                  ? Padding(
                      padding: EdgeInsets.only(
                        top: status.showsDriverCard ? 12 : 16,
                        bottom: 16,
                      ),
                      child: OrderProgressBar(
                        state: status.progressBarState,
                        atomSize: 44,
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            Text(
              status.sheetTitle,
              textAlign: TextAlign.right,
              style: AppTextStyles.arabicBold22.copyWith(
                color: status.sheetTitleColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              status.sheetSubtitle,
              textAlign: status.sheetSubtitleAlign,
              style: AppTextStyles.arabicRegular14.copyWith(
                color: AppColors.gray400,
                height: 1.5,
              ),
            ),
            ..._statusExtras(),
          ],
        ),
      ),
    );
  }

  List<Widget> _leadingExtras() {
    if (!status.showsDriverCard) return const [];

    final isCompleted = status == TrackingOrderStatus.completed;
    final name = (driverName ?? '').trim().isEmpty
        ? 'السائق'
        : driverName!.trim();
    final vehicle = (driverVehicleLabel ?? '').trim();
    final vehicleLabel =
        vehicle.isEmpty ? 'سائق' : (vehicle.startsWith('سائق') ? vehicle : 'سائق $vehicle');

    return [
      const SizedBox(height: 12),
      OrderDriverCard(
        name: name,
        imageUrl: driverAvatarUrl,
        vehicleLabel: vehicleLabel,
        rating: driverRating,
        action: isCompleted
            ? OrderDriverCardAction.bookmark
            : OrderDriverCardAction.call,
        onCallPressed: onCallDriver,
        onBookmarkPressed: onBookmarkDriver,
      ),
      if (!_isUncollapsed) const SizedBox(height: 16),
    ];
  }

  List<Widget> _statusExtras() {
    return switch (status) {
      TrackingOrderStatus.orderRejected => [
        const SizedBox(height: 16),
        const AppTextBox(
          type: AppTextBoxType.error,
          child: Text(
            'النظام ما قدر يوافق على هاد الطلب لتعرف السبب تواصل مع الدعم.',
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          text: 'تحتاج لمساعدة؟',
          type: AppButtonType.secondary,
          size: AppButtonSize.large,
          isExpanded: true,
          textStyle: AppTextStyles.arabicBold18,
          onPressed: onNeedHelp,
        ),
      ],
      TrackingOrderStatus.canceled => [
        const SizedBox(height: 16),
        AppTextBox(
          type: AppTextBoxType.error,
          child: Text(canceledReason.bannerMessage),
        ),
        const SizedBox(height: 16),
        AppButton(
          text: 'تحتاج لمساعدة؟',
          type: AppButtonType.secondary,
          size: AppButtonSize.large,
          isExpanded: true,
          textStyle: AppTextStyles.arabicBold18,
          onPressed: onNeedHelp,
        ),
      ],
      TrackingOrderStatus.searchingForDriver => [
        const SizedBox(height: 16),
        AddTipContainer(
          onTipSelected: (amount) {
            if (amount != null) onTipSelected?.call(amount);
          },
          onCustomPressed: onCustomTipPressed ?? onAddTip,
        ),
        const SizedBox(height: 16),
        AppButton(
          text: 'تعديل الطلب',
          type: AppButtonType.secondary,
          size: AppButtonSize.large,
          isExpanded: true,
          textStyle: AppTextStyles.arabicBold18,
          onPressed: onEditOrder,
        ),
        const SizedBox(height: 8),
        AppButton(
          text: 'إلغاء الطلب',
          type: AppButtonType.tertiary,
          size: AppButtonSize.large,
          isExpanded: true,
          foregroundColor: AppColors.error500,
          textStyle: AppTextStyles.arabicBold18,
          onPressed: onCancelOrder,
        ),
      ],
      TrackingOrderStatus.driverAssigned => [
        const SizedBox(height: 16),
        const AppTextBox(
          type: AppTextBoxType.warning,
          child: Text(
            'تم تعيين سائق. للمنطلبات الفورية بيتوجه للاستلام، وللمجدولة بينتظر وقت التنفيذ.',
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          text: 'تحتاج لمساعدة؟',
          type: AppButtonType.secondary,
          size: AppButtonSize.large,
          isExpanded: true,
          textStyle: AppTextStyles.arabicBold18,
          onPressed: onNeedHelp,
        ),
      ],
      TrackingOrderStatus.noDriverFound => [
        const SizedBox(height: 12),
        AppButton(
          text: 'إضافة إكرامية',
          type: AppButtonType.primary,
          size: AppButtonSize.large,
          isExpanded: true,
          textStyle: AppTextStyles.arabicBold18,
          onPressed: onAddTip,
        ),
        const SizedBox(height: 10),
        AppButton(
          text: 'إعادة المحاولة',
          type: AppButtonType.secondary,
          size: AppButtonSize.large,
          isExpanded: true,
          foregroundColor: AppColors.accent500,
          borderColor: AppColors.accent500,
          textStyle: AppTextStyles.arabicBold18,
          onPressed: onRetry,
        ),
        if (_isUncollapsed) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(child: Divider(color: AppColors.gray200)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'أو',
                  style: AppTextStyles.arabicRegular14.copyWith(
                    color: AppColors.gray400,
                  ),
                ),
              ),
              const Expanded(child: Divider(color: AppColors.gray200)),
            ],
          ),
          const SizedBox(height: 8),
          AppButton(
            text: 'إلغاء الطلب',
            type: AppButtonType.tertiary,
            size: AppButtonSize.large,
            isExpanded: true,
            foregroundColor: AppColors.error500,
            textStyle: AppTextStyles.arabicBold18,
            onPressed: onCancelOrder,
          ),
        ],
      ],
      TrackingOrderStatus.driverEnRouteToPickup => [
        if (pendingPickupPhase == PendingPickupPhase.onTheWay) ...[
          const SizedBox(height: 16),
          const AppTextBox(
            type: AppTextBoxType.warning,
            child: Text(
              'فيك تعدل الطلب لمرة واحدة قبل ما يوصل السائق لنقطة التعبئة',
            ),
          ),
          const SizedBox(height: 16),
          AppButton(
            text: 'تعديل الطلب',
            type: AppButtonType.secondary,
            size: AppButtonSize.large,
            isExpanded: true,
            textStyle: AppTextStyles.arabicBold18,
            onPressed: onEditOrder,
          ),
          const SizedBox(height: 8),
          AppButton(
            text: 'إلغاء الطلب',
            type: AppButtonType.tertiary,
            size: AppButtonSize.large,
            isExpanded: true,
            foregroundColor: AppColors.error500,
            textStyle: AppTextStyles.arabicBold18,
            onPressed: onCancelOrder,
          ),
        ] else ...[
          const SizedBox(height: 16),
          AppButton(
            text: 'تحتاج لمساعدة؟',
            type: AppButtonType.secondary,
            size: AppButtonSize.large,
            isExpanded: true,
            textStyle: AppTextStyles.arabicBold18,
            onPressed: onNeedHelp,
          ),
        ],
      ],
      TrackingOrderStatus.outForDelivery => [
        const SizedBox(height: 16),
        AppButton(
          text: 'تحتاج لمساعدة؟',
          type: AppButtonType.secondary,
          size: AppButtonSize.large,
          isExpanded: true,
          textStyle: AppTextStyles.arabicBold18,
          onPressed: onNeedHelp,
        ),
      ],
      TrackingOrderStatus.completed => [
        const SizedBox(height: 16),
        AppButton(
          text: 'قيم السائق',
          type: AppButtonType.primary,
          size: AppButtonSize.large,
          isExpanded: true,
          textStyle: AppTextStyles.arabicBold18,
          onPressed: onRateDriver,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: AppButton(
                text: 'إعادة الطلب',
                type: AppButtonType.secondary,
                size: AppButtonSize.large,
                isExpanded: true,
                textStyle: AppTextStyles.arabicBold18,
                onPressed: onReorder,
              ),
            ),
            const SizedBox(width: 8),
            AppButton(
              text: 'تفاصيل الطلب',
              type: AppButtonType.tertiary,
              size: AppButtonSize.large,
              textStyle: AppTextStyles.arabicBold16,
              showIcon: true,
              iconPosition: AppButtonIconPosition.left,
              icon: const SpecialArrowIcon(
                color: AppColors.primary500,
                size: 16,
              ),
              onPressed: onOrderDetails,
            ),
          ],
        ),
      ],
    };
  }
}
