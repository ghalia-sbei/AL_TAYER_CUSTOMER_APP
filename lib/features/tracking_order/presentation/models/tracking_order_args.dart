import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/widgets/order_progress_bar.dart';
import 'package:flutter/material.dart';

enum TrackingSheetMode { collapsed, uncollapsed }

/// Why a canceled order was canceled. Distinct from [TrackingOrderStatus.noDriverFound]
/// (short wait — user can still tip/retry). This timeout cancels the order entirely.
enum CanceledReason {
  /// User canceled the order themselves.
  userCanceled,

  /// No driver found after a long period — order is canceled.
  driverNotFoundTimeout,
}

extension CanceledReasonX on CanceledReason {
  String get bannerMessage => switch (this) {
    CanceledReason.userCanceled => 'تم إلغاء الطلب من قبلك',
    CanceledReason.driverNotFoundTimeout =>
      'تم إلغاء الطلب نتيجة عدم العثور على أي سائق بالوقت الحالي',
  };
}

/// Sub-phase while status is [TrackingOrderStatus.driverEnRouteToPickup].
enum PendingPickupPhase {
  /// Driver is en route to the pickup point — edit/cancel still allowed.
  onTheWay,

  /// Driver arrived and is loading — edit/cancel locked.
  loading,
}

/// Sub-phase while status is [TrackingOrderStatus.outForDelivery].
enum PendingDeliveryPhase {
  /// Driver is en route to the delivery point.
  onTheWay,

  /// Driver arrived and is unloading the shipment.
  unloading,
}

/// UI status for the tracking screen.
///
/// Backend order statuses (snake_case) map via [TrackingOrderStatusX.fromApiStatus]:
/// `searching_for_driver`, `driver_assigned`, `driver_en_route_to_pickup`,
/// `out_for_delivery`, `completed`, `cancelled`.
///
/// Immediate-order accept may currently skip a distinct `driver_assigned`
/// broadcast and send `driver_en_route_to_pickup` only (backend bug). UI must
/// treat `driver_en_route_to_pickup` as sufficient — do not wait for
/// `driver_assigned`.
///
/// [noDriverFound] / [orderRejected] are client/UX-only (not order enum values).
enum TrackingOrderStatus {
  searchingForDriver,
  driverAssigned,
  driverEnRouteToPickup,
  outForDelivery,
  completed,
  canceled,
  noDriverFound,
  orderRejected,
}

extension TrackingOrderStatusX on TrackingOrderStatus {
  /// Maps API `status` string → UI enum. Unknown / empty → [searchingForDriver].
  static TrackingOrderStatus fromApiStatus(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'searching_for_driver':
        return TrackingOrderStatus.searchingForDriver;
      case 'driver_assigned':
        return TrackingOrderStatus.driverAssigned;
      case 'driver_en_route_to_pickup':
        return TrackingOrderStatus.driverEnRouteToPickup;
      case 'out_for_delivery':
        return TrackingOrderStatus.outForDelivery;
      case 'completed':
        return TrackingOrderStatus.completed;
      case 'cancelled':
      case 'canceled':
        return TrackingOrderStatus.canceled;
      default:
        return TrackingOrderStatus.searchingForDriver;
    }
  }

  String get appBarTitle => switch (this) {
    TrackingOrderStatus.searchingForDriver => 'البحث عن سائق',
    TrackingOrderStatus.driverAssigned => 'تم تعيين سائق',
    TrackingOrderStatus.driverEnRouteToPickup => 'بالطريق للاستلام',
    TrackingOrderStatus.outForDelivery => 'بالطريق للتسليم',
    TrackingOrderStatus.completed => 'مكتمل',
    TrackingOrderStatus.canceled => 'ملغى',
    TrackingOrderStatus.noDriverFound => 'لم نعثر على سائق',
    TrackingOrderStatus.orderRejected => 'مرفوض',
  };

  OrderProgressBarState get progressBarState => switch (this) {
    TrackingOrderStatus.searchingForDriver =>
      OrderProgressBarState.searchingForDriver,
    TrackingOrderStatus.driverAssigned =>
      OrderProgressBarState.driverFoundAndScheduled,
    TrackingOrderStatus.driverEnRouteToPickup =>
      OrderProgressBarState.pendingPickup,
    TrackingOrderStatus.outForDelivery =>
      OrderProgressBarState.pendingDelivery,
    TrackingOrderStatus.completed => OrderProgressBarState.completed,
    TrackingOrderStatus.canceled => OrderProgressBarState.canceled,
    TrackingOrderStatus.noDriverFound => OrderProgressBarState.noDriverFound,
    TrackingOrderStatus.orderRejected => OrderProgressBarState.orderRejected,
  };

  String get sheetTitle => switch (this) {
    TrackingOrderStatus.searchingForDriver => 'عم ندورلك على سائق!',
    TrackingOrderStatus.driverAssigned => 'لقينا سائق لطلبك!',
    TrackingOrderStatus.driverEnRouteToPickup => 'السائق جاي لعندك!',
    TrackingOrderStatus.outForDelivery => 'شحنتك بالطريق!',
    TrackingOrderStatus.completed => 'وصلت بالسلامة!',
    TrackingOrderStatus.canceled => 'تم إلغاء الطلب',
    TrackingOrderStatus.noDriverFound => 'لسا ما لقينا سائق!',
    TrackingOrderStatus.orderRejected => 'تم رفض الطلب',
  };

  Color get sheetTitleColor => switch (this) {
    TrackingOrderStatus.noDriverFound => AppColors.error500,
    _ => AppColors.primary800,
  };

  String get sheetSubtitle => switch (this) {
    TrackingOrderStatus.searchingForDriver =>
      'عم ندور على أقرب سائق متاح لطلبك، ثواني وبنرجعلك.',
    TrackingOrderStatus.driverAssigned =>
      'السائق قبل الطلب. للمنطلبات الفورية بيتوجه للاستلام، وللمجدولة بينتظر وقت التنفيذ.',
    TrackingOrderStatus.driverEnRouteToPickup =>
      'السائق بالطريق لنقطة التعبئة. فيك تعدل الطلب لمرة واحدة قبل ما يوصل.',
    TrackingOrderStatus.outForDelivery =>
      'تم التحميل والسائق متجه لنقطة / نقاط التسليم.',
    TrackingOrderStatus.completed =>
      'تم تسليم الشحنة بنجاح. قيّم تجربتك مع السائق.',
    TrackingOrderStatus.canceled =>
      'تم إلغاء الطلب ولن يكمل مسار التوصيل.',
    TrackingOrderStatus.noDriverFound =>
      'ما قدرنا نلاقي سائق بهاللحظة. جرب تضيف إكرامية أو أعد المحاولة.',
    TrackingOrderStatus.orderRejected =>
      'النظام ما قدر يوافق على هاد الطلب. تواصل مع الدعم لتعرف السبب.',
  };

  TextAlign get sheetSubtitleAlign => switch (this) {
    TrackingOrderStatus.searchingForDriver => TextAlign.right,
    _ => TextAlign.right,
  };

  bool get showSupportInAppBar => switch (this) {
    TrackingOrderStatus.orderRejected => false,
    TrackingOrderStatus.outForDelivery => false,
    _ => true,
  };

  bool get showsDriverCard => switch (this) {
    TrackingOrderStatus.driverAssigned ||
    TrackingOrderStatus.driverEnRouteToPickup ||
    TrackingOrderStatus.outForDelivery ||
    TrackingOrderStatus.completed => true,
    _ => false,
  };

  /// Live driver marker is relevant once a driver is on the trip.
  bool get tracksDriverLocation => switch (this) {
    TrackingOrderStatus.driverAssigned ||
    TrackingOrderStatus.driverEnRouteToPickup ||
    TrackingOrderStatus.outForDelivery => true,
    _ => false,
  };
}

class TrackingOrderArgs {
  const TrackingOrderArgs({
    this.orderId,
    this.driverId,
    this.driverName,
    this.driverAvatarUrl,
    this.status = TrackingOrderStatus.searchingForDriver,
    this.initialMode = TrackingSheetMode.uncollapsed,
    this.canceledReason = CanceledReason.userCanceled,
    this.pendingPickupPhase = PendingPickupPhase.onTheWay,
    this.pendingDeliveryPhase = PendingDeliveryPhase.onTheWay,
    this.mapSnackbarMessage,
  });

  final int? orderId;
  final int? driverId;
  final String? driverName;
  final String? driverAvatarUrl;
  final TrackingOrderStatus status;
  final TrackingSheetMode initialMode;

  /// Used when [status] is [TrackingOrderStatus.canceled].
  final CanceledReason canceledReason;

  /// Used when [status] is [TrackingOrderStatus.driverEnRouteToPickup].
  final PendingPickupPhase pendingPickupPhase;

  /// Used when [status] is [TrackingOrderStatus.outForDelivery].
  final PendingDeliveryPhase pendingDeliveryPhase;

  final String? mapSnackbarMessage;
}
