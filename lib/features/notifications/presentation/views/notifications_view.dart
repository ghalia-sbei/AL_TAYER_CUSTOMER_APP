import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/features/notifications/data/models/notification_item_model.dart';
import 'package:al_tayer_customer_app/features/notifications/presentation/view_models/notifications/notifications_cubit.dart';
import 'package:al_tayer_customer_app/features/notifications/presentation/widgets/notification_card.dart';
import 'package:al_tayer_customer_app/features/tracking_order/presentation/models/tracking_order_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  var _selectedTab = 0; // 0 = الإشعارات, 1 = العروض

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ كود الخصم')));
  }

  @override
  void initState() {
    super.initState();
    context.read<NotificationsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<NotificationsCubit, NotificationsState>(
        listenWhen: (previous, current) =>
            previous.errorMessage != current.errorMessage,
        listener: (context, state) {
          if (state.errorMessage == null) return;
          AppSnackbar.show(
            context,
            text: state.errorMessage!,
            type: AppSnackbarType.error,
          );
          context.read<NotificationsCubit>().clearError();
        },
        builder: (context, state) {
          final isNotificationsTab = _selectedTab == 0;
          final notifications = state.notifications;
          final promotions = state.promotions;
          final currentItems = isNotificationsTab ? notifications : promotions;
          final isLoadingMore = isNotificationsTab
              ? state.isLoadingMoreNotifications
              : state.isLoadingMorePromotions;
          final promotionsCount = state.promotionsTotal > 0
              ? state.promotionsTotal
              : promotions.length;
          final notificationsCount = state.notificationsTotal > 0
              ? state.notificationsTotal
              : notifications.length;

          return Scaffold(
            backgroundColor: AppColors.gray100,
            appBar: AppBarTitleTabsBack(
              title: 'مركز التنبيهات',
              labels: [
                'الإشعارات ($notificationsCount)',
                'العروض ($promotionsCount)',
              ],
              selectedIndex: _selectedTab,
              onChanged: (index) => setState(() => _selectedTab = index),
              onBackPressed: () => context.pop(),
              backgroundColor: AppColors.gray50,
            ),
            body: SafeArea(
              child: state.isLoading &&
                      notifications.isEmpty &&
                      promotions.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : currentItems.isEmpty
                  ? _buildEmptyState(isNotificationsTab: isNotificationsTab)
                  : _buildList(
                      items: currentItems,
                      isNotificationsTab: isNotificationsTab,
                      isLoadingMore: isLoadingMore,
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState({required bool isNotificationsTab}) {
    if (isNotificationsTab) {
      return const Center(
        child: EmptyComponent(
          iconAsset: AppAssets.emptyNotificationsIcon,
          text: 'ما في إشعارات',
          text2:
              'كل أمورك تمام! رح تظهر التنبيهات وإشعارات التتبع هون أول ما تبدأ بطلبك الجديد.',
          button: false,
        ),
      );
    }

    return const Center(
      child: EmptyComponent(
        iconAsset: AppAssets.emptyPromotionsIcon,
        text: 'ما في عروض',
        text2:
            'كل أمورك تمام! رح تظهر الخصومات والتخفيضات المميزة هون أول ما ينزل كود أو عرض جديد يوفّر عليك.',
        button: false,
      ),
    );
  }

  Widget _buildList({
    required List<NotificationItemModel> items,
    required bool isNotificationsTab,
    required bool isLoadingMore,
  }) {
    return NotificationListener<ScrollNotification>(
      onNotification: (scroll) {
        if (scroll.metrics.pixels < scroll.metrics.maxScrollExtent - 200) {
          return false;
        }
        final cubit = context.read<NotificationsCubit>();
        if (isNotificationsTab) {
          cubit.loadMoreNotifications();
        } else {
          cubit.loadMorePromotions();
        }
        return false;
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        itemCount: items.length + (isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }

          final item = items[index];
          if (isNotificationsTab) {
            return NotificationCard(
              type: NotificationCardType.notification,
              title: item.title,
              subtitle: item.body,
              dateLabel: item.dateLabel,
              isRead: item.isRead,
              onTap: () => _onNotificationTap(item),
            );
          }

          return NotificationCard(
            type: NotificationCardType.promotion,
            title: item.title,
            subtitle: item.body,
            dateLabel: item.dateLabel,
            isRead: item.isRead,
            discountRateLabel: item.discountRateLabel.isEmpty
                ? null
                : item.discountRateLabel,
            discountCode:
                item.discountCode.isEmpty ? null : item.discountCode,
            onCopyCode: item.discountCode.isEmpty
                ? null
                : () => _copyCode(item.discountCode),
            onTap: () => _onNotificationTap(item),
          );
        },
      ),
    );
  }

  void _onNotificationTap(NotificationItemModel item) {
    if (!item.isRead) {
      context.read<NotificationsCubit>().markAsRead(item.id);
    }

    final nextScreen = item.payload?.nextScreen ?? '';
    if (nextScreen == 'order_tracking') {
      context.pushNamed(
        RouteNames.trackingOrder,
        extra: TrackingOrderArgs(orderId: item.payload?.orderId),
      );
    }
  }
}
