import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/features/favorite_drivers/presentation/widgets/filter_tag.dart';
import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/view_models/my_orders/my_orders_cubit.dart';
import 'package:al_tayer_customer_app/features/orders/presentation/widgets/my_order_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class MyOrdersView extends StatefulWidget {
  const MyOrdersView({super.key});

  @override
  State<MyOrdersView> createState() => _MyOrdersViewState();
}

class _MyOrdersViewState extends State<MyOrdersView> {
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
      subtitle: 'ما عندك أي طلبات مجدولة بالأيام الجاية.',
    ),
    _EmptyOrdersCopy(
      iconAsset: AppAssets.emptyOrdersOngoingIcon,
      title: 'ما في طلبات جارية حالياً',
      subtitle: 'ما عندك أي طلب نشط قيد التنفيذ هلق.',
    ),
    _EmptyOrdersCopy(
      iconAsset: AppAssets.emptyOrdersCompletedIcon,
      title: 'ما في طلبات مكتملة حالياً',
      subtitle: 'لسه ما أكملت أي طلب.',
    ),
    _EmptyOrdersCopy(
      iconAsset: AppAssets.emptyOrdersCancelledIcon,
      title: 'ما في طلبات ملغية حالياً',
      subtitle: 'ما في أي طلب ملغي حالياً.',
    ),
  ];

  var _selectedTagIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<MyOrdersCubit>().load();
  }

  OrderStatusTag? _mapStatus(String status) => switch (status) {
        'pending_confirmation' ||
        'searching_for_driver' ||
        'driver_assigned' =>
          null,
        'driver_en_route_to_pickup' || 'out_for_delivery' =>
          OrderStatusTag.ongoing,
        'completed' => OrderStatusTag.completed,
        'cancelled' => OrderStatusTag.cancelled,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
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
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    return FilterTag(
                      text: _tags[index],
                      state: _selectedTagIndex == index
                          ? FilterTagState.active
                          : FilterTagState.inactive,
                      onTap: () {
                        setState(() => _selectedTagIndex = index);
                        context.read<MyOrdersCubit>().selectTab(index);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: BlocConsumer<MyOrdersCubit, MyOrdersState>(
                  listenWhen: (prev, curr) =>
                      prev.errorMessage != curr.errorMessage,
                  listener: (context, state) {
                    if (state.errorMessage != null) {
                      AppSnackbar.show(
                        context,
                        text: state.errorMessage!,
                        type: AppSnackbarType.error,
                      );
                      context.read<MyOrdersCubit>().clearError();
                    }
                  },
                  builder: (context, state) {
                    if (state.isLoading && state.orders.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state.orders.isEmpty) {
                      return _buildEmptyState();
                    }

                    return NotificationListener<ScrollNotification>(
                      onNotification: (scroll) {
                        if (scroll.metrics.pixels >=
                            scroll.metrics.maxScrollExtent - 200) {
                          context.read<MyOrdersCubit>().loadMore();
                        }
                        return false;
                      },
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        itemCount: state.orders.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final order = state.orders[index];
                          return _buildOrderCard(order);
                        },
                      ),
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

  Widget _buildOrderCard(OrderModel order) {
    final statusTag = _mapStatus(order.status);
    final type = order.isPriority
        ? MyOrderCardType.priority
        : MyOrderCardType.defaultType;

    return MyOrderCard(
      type: type,
      statusTag: statusTag ?? OrderStatusTag.scheduled,
      orderId: order.orderNumber,
      dateLabel: _extractDate(order.createdAt),
      timeLabel: _extractTime(order.createdAt),
      pickupTitle: 'نقطة التعبئة',
      pickupSubtitle: order.pickupAddress,
      deliveryTitle: 'نقطة التسليم الأخيرة',
      deliverySubtitle: order.dropoffAddress,
      midStopsCount: order.midStopsCount > 0 ? order.midStopsCount : null,
      priceLabel: order.financial?.finalPriceLabel ?? '',
      vehicleLabel: order.vehicleName,
      onTap: () => context.pushNamed(
        RouteNames.orderDetails,
        extra: order.id,
      ),
    );
  }

  Widget _buildEmptyState() {
    final empty = _emptyStates[_selectedTagIndex];
    return Center(
      child: EmptyComponent(
        iconAsset: empty.iconAsset,
        text: empty.title,
        text2: empty.subtitle,
        button: false,
      ),
    );
  }

  String _extractDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final parts = raw.split(' ');
    if (parts.isEmpty) return raw;
    final dateParts = parts.first.split('-');
    if (dateParts.length == 3) return '${dateParts[2]}/${dateParts[1]}/${dateParts[0]}';
    return parts.first;
  }

  String _extractTime(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final parts = raw.split(' ');
    if (parts.length >= 2) return parts.sublist(1).join(' ');
    return '';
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
