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

/// Sub-phase while status is [TrackingOrderStatus.pendingPickup].
enum PendingPickupPhase {
  /// Driver is en route to the pickup point — edit/cancel still allowed.
  onTheWay,

  /// Driver arrived and is loading — edit/cancel locked.
  loading,
}

/// Sub-phase while status is [TrackingOrderStatus.pendingDelivery].
/// Sheet UI is the same; map/driver location differ (wired later).
enum PendingDeliveryPhase {
  /// Driver is en route to the delivery point.
  onTheWay,

  /// Driver arrived and is unloading the shipment.
  unloading,
}

enum TrackingOrderStatus {
  waiting,
  orderRejected,
  searchingForDriver,
  noDriverFound,
  canceled,
  pendingPickup,
  pendingDelivery,
  completed,
}

extension TrackingOrderStatusX on TrackingOrderStatus {
  String get appBarTitle => switch (this) {
    TrackingOrderStatus.waiting => 'بانتظار التأكيد',
    TrackingOrderStatus.orderRejected => 'مرفوض',
    TrackingOrderStatus.searchingForDriver => 'البحث عن سائق',
    TrackingOrderStatus.noDriverFound => 'لم نعثر على سائق',
    TrackingOrderStatus.canceled => 'ملغى',
    TrackingOrderStatus.pendingPickup => 'بالطريق للاستلام',
    TrackingOrderStatus.pendingDelivery => 'بالطريق للتسليم',
    TrackingOrderStatus.completed => 'مكتمل',
  };

  OrderProgressBarState get progressBarState => switch (this) {
    TrackingOrderStatus.waiting => OrderProgressBarState.waiting,
    TrackingOrderStatus.orderRejected => OrderProgressBarState.orderRejected,
    TrackingOrderStatus.searchingForDriver =>
      OrderProgressBarState.searchingForDriver,
    TrackingOrderStatus.noDriverFound => OrderProgressBarState.noDriverFound,
    TrackingOrderStatus.canceled => OrderProgressBarState.canceled,
    TrackingOrderStatus.pendingPickup => OrderProgressBarState.pendingPickup,
    TrackingOrderStatus.pendingDelivery =>
      OrderProgressBarState.pendingDelivery,
    TrackingOrderStatus.completed => OrderProgressBarState.completed,
  };

  String get sheetTitle => switch (this) {
    TrackingOrderStatus.waiting => 'طلبك وصلنا!',
    TrackingOrderStatus.orderRejected => 'تم رفض الطلب',
    TrackingOrderStatus.searchingForDriver => 'عم ندورلك على سائق!',
    TrackingOrderStatus.noDriverFound => 'لسا ما لقينا سائق!',
    TrackingOrderStatus.canceled => 'تم إلغاء الطلب',
    TrackingOrderStatus.pendingPickup => 'السائق جاي لعندك!',
    TrackingOrderStatus.pendingDelivery => 'شحنتك بالطريق!',
    TrackingOrderStatus.completed => 'وصلت بالسلامة!',
  };

  Color get sheetTitleColor => switch (this) {
    TrackingOrderStatus.noDriverFound => AppColors.error500,
    _ => AppColors.gray950,
  };

  String get sheetSubtitle => switch (this) {
    TrackingOrderStatus.waiting =>
      'عم نراجع طلبك لنتأكد من كل التفاصيل، وما رح يطول الموضوع.',
    TrackingOrderStatus.orderRejected =>
      'طلبك انرفض وما عاد عم يتابع. إذا احتجت مساعدة، فريق الدعم جاهز يساعدك.',
    TrackingOrderStatus.searchingForDriver =>
      'عم نبحث عن أقرب سائق متاح لطلبك، وما رح يطول الموضوع.',
    TrackingOrderStatus.noDriverFound =>
      'ما قدرنا نلاقي سائق حالياً، فيك تزيد الإكرامية أو تنتظر شوي ونجرب مرة تانية.',
    TrackingOrderStatus.canceled =>
      'تم إلغاء طلبك، وإذا كان عندك أي استفسار أو احتجت مساعدة، فريق الدعم جاهز لمساعدتك.',
    TrackingOrderStatus.pendingPickup =>
      'تم قبول طلبك، والسائق بالطريق إلى نقطة الاستلام، فيك تتابع موقعه مباشرة من الخريطة.',
    TrackingOrderStatus.pendingDelivery =>
      'تم استلام الشحنة، والسائق متجه لنقطة التسليم، تابع الرحلة لحظة بلحظة.',
    TrackingOrderStatus.completed =>
      'تم تسليم الشحنة بنجاح، شكراً لاختيارك تطبيقنا ونتمنى نشوفك بطلباتك الجاية.',
  };

  TextAlign get sheetSubtitleAlign => switch (this) {
    TrackingOrderStatus.waiting => TextAlign.center,
    TrackingOrderStatus.orderRejected => TextAlign.right,
    TrackingOrderStatus.searchingForDriver => TextAlign.right,
    TrackingOrderStatus.noDriverFound => TextAlign.right,
    TrackingOrderStatus.canceled => TextAlign.right,
    TrackingOrderStatus.pendingPickup => TextAlign.right,
    TrackingOrderStatus.pendingDelivery => TextAlign.right,
    TrackingOrderStatus.completed => TextAlign.right,
  };

  bool get showSupportInAppBar => switch (this) {
    TrackingOrderStatus.waiting => true,
    TrackingOrderStatus.orderRejected => false,
    TrackingOrderStatus.searchingForDriver => true,
    TrackingOrderStatus.noDriverFound => true,
    TrackingOrderStatus.canceled => true,
    TrackingOrderStatus.pendingPickup => true,
    TrackingOrderStatus.pendingDelivery => false,
    TrackingOrderStatus.completed => true,
  };

  bool get showsDriverCard => switch (this) {
    TrackingOrderStatus.pendingPickup ||
    TrackingOrderStatus.pendingDelivery ||
    TrackingOrderStatus.completed => true,
    _ => false,
  };
}

class TrackingOrderArgs {
  const TrackingOrderArgs({
    this.status = TrackingOrderStatus.waiting,
    this.initialMode = TrackingSheetMode.uncollapsed,
    this.canceledReason = CanceledReason.userCanceled,
    this.pendingPickupPhase = PendingPickupPhase.onTheWay,
    this.pendingDeliveryPhase = PendingDeliveryPhase.onTheWay,
    this.mapSnackbarMessage,
  });

  final TrackingOrderStatus status;
  final TrackingSheetMode initialMode;

  /// Used when [status] is [TrackingOrderStatus.canceled]. Static until backend wiring.
  final CanceledReason canceledReason;

  /// Used when [status] is [TrackingOrderStatus.pendingPickup].
  final PendingPickupPhase pendingPickupPhase;

  /// Used when [status] is [TrackingOrderStatus.pendingDelivery].
  /// UI is identical across phases for now (map differences later).
  final PendingDeliveryPhase pendingDeliveryPhase;

  /// Floating [AppSnackbar] message above the sheet. From backend later; null = hidden.
  final String? mapSnackbarMessage;
}
