import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/filter_tag.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/views/order_details_view.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/my_order_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MyOrdersView extends StatefulWidget {
  const MyOrdersView({super.key});

  @override
  State<MyOrdersView> createState() => _MyOrdersViewState();
}

class _MyOrdersViewState extends State<MyOrdersView> {
  /// Toggle to preview empty states for every filter.
  static const bool _showEmptyOrders = false;

  static const _tags = ['الكل', 'مجدولة', 'جارية', 'مكتملة', 'ملغاة'];

  static const _emptyStates = [
    _EmptyOrdersCopy(
      iconAsset: AppAssets.emptyOrdersIcon,
      title: 'مافي أي طلبات عندك',
      subtitle:
          'سجل الطلبات عندك فاضي بالكامل، الساحة ناظرتك، حوّل حالتك لـ متاح وابدأ بجني الأرباح فوراً',
    ),
    _EmptyOrdersCopy(
      iconAsset: AppAssets.emptyOrdersScheduledIcon,
      title: 'ما في طلبات مجدولة حالياً',
      subtitle:
          'ما عندك أي طلبات مجدولة بالأيام الجاية. تابع ساحة العمل لحتى تحجز طلبات وتثبّت جدولك.',
    ),
    _EmptyOrdersCopy(
      iconAsset: AppAssets.emptyOrdersOngoingIcon,
      title: 'ما في طلبات جارية حالياً',
      subtitle:
          'ما عندك أي طلب نشط قيد التنفيذ هلق. روح على ساحة العمل لتصطاد طلب جديد وتبلّش رحلتك.',
    ),
    _EmptyOrdersCopy(
      iconAsset: AppAssets.emptyOrdersCompletedIcon,
      title: 'ما في طلبات مكتملة حالياً',
      subtitle:
          'لسه ما أكملت أي طلب. حوّل حالتك لـ متاح وابدأ بتوصيل الطلبات لتوثّق طلباتك مكتملة هون!',
    ),
    _EmptyOrdersCopy(
      iconAsset: AppAssets.emptyOrdersCancelledIcon,
      title: 'ما في طلبات ملغية حالياً',
      subtitle:
          'أول عملية شحن أو دفعة أو مكافأة رح تظهر هون مباشرة حتى تتابع حركة محفظتك بسهولة.',
    ),
  ];

  var _selectedTagIndex = 0;

  final _orders = const [
    _OrderItem(
      type: MyOrderCardType.priority,
      statusTag: OrderStatusTag.completed,
      orderId: '348R0YUFN',
      dateLabel: '12/07/2026',
      timeLabel: '02:00 PM',
      pickupTitle: 'نقطة التعبئة',
      pickupSubtitle: 'الباء الجديد, شارع الثورة, دمشق',
      deliveryTitle: 'نقطة التسليم الأخيرة',
      deliverySubtitle: 'مدينة الشباب, كفرسوسة, دمشق',
      midStopsCount: 3,
      priceLabel: '50,000 ل.س',
      vehicleLabel: 'فان',
    ),
    _OrderItem(
      type: MyOrderCardType.defaultType,
      statusTag: OrderStatusTag.cancelled,
      orderId: '348R0YUFN',
      dateLabel: '12/07/2026',
      timeLabel: '02:00 PM',
      pickupTitle: 'نقطة التعبئة',
      pickupSubtitle: 'الباء الجديد, شارع الثورة, دمشق',
      deliveryTitle: 'نقطة التسليم الأخيرة',
      deliverySubtitle: 'مدينة الشباب, كفرسوسة, دمشق',
      midStopsCount: 3,
      priceLabel: '50,000 ل.س',
      vehicleLabel: 'فان',
    ),
    _OrderItem(
      type: MyOrderCardType.defaultType,
      statusTag: OrderStatusTag.scheduled,
      orderId: '348R0YUFN',
      dateLabel: '12/07/2026',
      timeLabel: '02:00 PM',
      pickupTitle: 'نقطة التعبئة',
      pickupSubtitle: 'الباء الجديد, شارع الثورة, دمشق',
      deliveryTitle: 'نقطة التسليم الأخيرة',
      deliverySubtitle: 'مدينة الشباب, كفرسوسة, دمشق',
      midStopsCount: 3,
      priceLabel: '50,000 ل.س',
      vehicleLabel: 'فان',
    ),
    _OrderItem(
      type: MyOrderCardType.priority,
      statusTag: OrderStatusTag.scheduled,
      orderId: '348R0YUFN',
      dateLabel: '12/07/2026',
      timeLabel: '02:00 PM',
      pickupTitle: 'نقطة التعبئة',
      pickupSubtitle: 'الباء الجديد, شارع الثورة, دمشق',
      deliveryTitle: 'نقطة التسليم الأخيرة',
      deliverySubtitle: 'مدينة الشباب, كفرسوسة, دمشق',
      midStopsCount: 3,
      priceLabel: '50,000 ل.س',
      vehicleLabel: 'فان',
    ),
    _OrderItem(
      type: MyOrderCardType.defaultType,
      statusTag: OrderStatusTag.ongoing,
      orderId: '348R0YUFN',
      dateLabel: '12/07/2026',
      timeLabel: '02:00 PM',
      pickupTitle: 'نقطة التعبئة',
      pickupSubtitle: 'الباء الجديد, شارع الثورة, دمشق',
      deliveryTitle: 'نقطة التسليم الأخيرة',
      deliverySubtitle: 'مدينة الشباب, كفرسوسة, دمشق',
      midStopsCount: 3,
      priceLabel: '50,000 ل.س',
      vehicleLabel: 'فان',
    ),
  ];

  List<_OrderItem> get _allOrders => _showEmptyOrders
      ? const []
      : _orders
            .where((order) => order.type != MyOrderCardType.forHome)
            .toList();

  List<_OrderItem> get _filteredOrders {
    if (_selectedTagIndex == 0) return _allOrders;

    final tag = switch (_selectedTagIndex) {
      1 => OrderStatusTag.scheduled,
      2 => OrderStatusTag.ongoing,
      3 => OrderStatusTag.completed,
      4 => OrderStatusTag.cancelled,
      _ => null,
    };

    return _allOrders.where((order) => order.statusTag == tag).toList();
  }

  _EmptyOrdersCopy get _currentEmpty => _emptyStates[_selectedTagIndex];

  @override
  Widget build(BuildContext context) {
    final orders = _filteredOrders;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'طلباتي',
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              SizedBox(
                height: 30,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _tags.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    return FilterTag(
                      text: _tags[index],
                      state: _selectedTagIndex == index
                          ? FilterTagState.active
                          : FilterTagState.inactive,
                      onTap: () => setState(() => _selectedTagIndex = index),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: orders.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        itemCount: orders.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          return MyOrderCard(
                            type: order.type,
                            statusTag: order.statusTag,
                            orderId: order.orderId,
                            dateLabel: order.dateLabel,
                            timeLabel: order.timeLabel,
                            pickupTitle: order.pickupTitle,
                            pickupSubtitle: order.pickupSubtitle,
                            deliveryTitle: order.deliveryTitle,
                            deliverySubtitle: order.deliverySubtitle,
                            midStopsCount: order.midStopsCount,
                            priceLabel: order.priceLabel,
                            vehicleLabel: order.vehicleLabel,
                            onTap:
                                order.statusTag == OrderStatusTag.scheduled ||
                                    order.statusTag == OrderStatusTag.ongoing ||
                                    order.statusTag ==
                                        OrderStatusTag.completed ||
                                    order.statusTag == OrderStatusTag.cancelled
                                ? () => context.pushNamed(
                                      RouteNames.orderDetails,
                                      extra: OrderDetailsArgs(
                                        isPriority:
                                            order.type ==
                                            MyOrderCardType.priority,
                                        statusTag:
                                            order.statusTag ??
                                            OrderStatusTag.scheduled,
                                        orderId: order.orderId ?? '348R0YUFN',
                                        dateLabel:
                                            order.dateLabel ?? '12/07/2026',
                                        timeLabel:
                                            order.timeLabel ?? '02:00 PM',
                                      ),
                                    )
                                : null,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final empty = _currentEmpty;
    return Center(
      child: EmptyComponent(
        iconAsset: empty.iconAsset,
        text: empty.title,
        text2: empty.subtitle,
        button: false,
      ),
    );
  }
}

class _EmptyOrdersCopy {
  const _EmptyOrdersCopy({
    required this.iconAsset,
    required this.title,
    required this.subtitle,
  });

  final String iconAsset;
  final String title;
  final String subtitle;
}

class _OrderItem {
  const _OrderItem({
    required this.type,
    required this.pickupTitle,
    required this.pickupSubtitle,
    required this.deliveryTitle,
    required this.deliverySubtitle,
    required this.priceLabel,
    required this.vehicleLabel,
    this.statusTag,
    this.orderId,
    this.dateLabel,
    this.timeLabel,
    this.midStopsCount,
  });

  final MyOrderCardType type;
  final OrderStatusTag? statusTag;
  final String? orderId;
  final String? dateLabel;
  final String? timeLabel;
  final String pickupTitle;
  final String pickupSubtitle;
  final String deliveryTitle;
  final String deliverySubtitle;
  final int? midStopsCount;
  final String priceLabel;
  final String vehicleLabel;
}
