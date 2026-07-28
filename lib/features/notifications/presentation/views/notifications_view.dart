import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/features/notifications/presentation/widgets/notification_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  /// Toggle to preview empty states.
  static const bool _showEmptyNotifications = false;
  static const bool _showEmptyPromotions = false;

  var _selectedTab = 0; // 0 = الإشعارات, 1 = العروض

  final _notifications = const [
    _NotificationItem(
      title: 'جاهزين للانطلاق!',
      subtitle: 'لقينا سائق لشحناتك، اكمل هلق بطريقة أمكان التحميل الباقية.',
      dateLabel: 'منذ دقيقة',
    ),
    _NotificationItem(
      title: 'شحنتك بالطريق',
      subtitle:
          'السائق استلم الطرد وبدأ رحلته. فيك تتابع رحلته ع الخريطة خطوة بخطوة.',
      dateLabel: 'منذ 15 دقيقة',
    ),
    _NotificationItem(
      title: 'وصلت بالسلامة!',
      subtitle: 'تم تفريغ وتسليم البضاعة للمستلم بنجاح. شكراً لثقتك بنا.',
      dateLabel: 'منذ ساعتين',
    ),
    _NotificationItem(
      title: 'العرض علينا والتوصيل لعينك',
      subtitle:
          'استخدم كود (MOVEZ4) واحصل ع خصم 15% على رحلة شحنك الجاية هاد الأسبوع.',
      dateLabel: 'البارحة',
    ),
    _NotificationItem(
      title: 'تحديث بخصوص طلبك',
      subtitle:
          'تأخر تسليم الشحنة لعدم توافر المستلم. السائق في طريقه لإرجاع البضاعة إليك.',
      dateLabel: 'منذ 3 أيام',
    ),
  ];

  final _promotions = const [
    _PromotionItem(
      title: 'أهلاً بك في "الطاير"!',
      subtitle: 'خصم 20% على أول رحلة شحن إلك لتجرب خدماتنا السريعة والآمنة.',
      dateLabel: 'ينتهي بـ 31/08/2026',
      discountRateLabel: 'نسبة الخصم: 20%',
      discountCode: 'MOVEFIRST',
    ),
    _PromotionItem(
      title: 'عطلة مريحة وتوصيل موفّر',
      subtitle:
          'وفّر 15% على أي طلب توصيل بنهاية يوم الجمعة والسبت من هذا الأسبوع.',
      dateLabel: 'ينتهي بعد يومين',
      discountRateLabel: 'نسبة الخصم: 15%',
      discountCode: 'WEEKEND15',
    ),
    _PromotionItem(
      title: 'نقل بضائعك الكبيرة صار أوفر',
      subtitle:
          'خصم ثابت بقيمة 15,000 ل.س عند حجز شاحنة أو بيك أب لنقل الأغراض الثقيلة.',
      dateLabel: 'ينتهي بـ 15/09/2026',
      discountRateLabel: 'نسبة الخصم: ثابت (150 ل.س)',
      discountCode: 'HEAVYMOVE',
    ),
    _PromotionItem(
      title: 'شكراً لأنك شريك رحلتنا',
      subtitle:
          'خصم خاص ومميز لك لخصم 10% على كل مشاوير الشحن الجاية لباب بيتك.',
      dateLabel: 'ينتهي بـ 31/12/2026',
      discountRateLabel: 'نسبة الخصم: 10%',
      discountCode: 'LOYAL10',
    ),
    _PromotionItem(
      title: 'طلباتك الصغيرة بأمان وسرعة',
      subtitle:
          'خصم 25% على توصيل المستندات والوجبات والطرود الصغيرة عبر الدراجة النارية.',
      dateLabel: 'ينتهي بـ 10/08/2026',
      discountRateLabel: 'نسبة الخصم: 25%',
      discountCode: 'RAPID25',
    ),
  ];

  List<_NotificationItem> get _notificationsList =>
      _showEmptyNotifications ? const [] : _notifications;

  List<_PromotionItem> get _promotionsList =>
      _showEmptyPromotions ? const [] : _promotions;

  bool get _isNotificationsTab => _selectedTab == 0;

  bool get _isEmpty => _isNotificationsTab
      ? _notificationsList.isEmpty
      : _promotionsList.isEmpty;

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ كود الخصم')));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleTabsBack(
          title: 'مركز التنبيهات',
          labels: [
            'الإشعارات (${_notificationsList.length})',
            'العروض (${_promotionsList.length})',
          ],
          selectedIndex: _selectedTab,
          onChanged: (index) => setState(() => _selectedTab = index),
          onBackPressed: () => context.pop(),
          backgroundColor: AppColors.gray50,
        ),
        body: SafeArea(child: _isEmpty ? _buildEmptyState() : _buildList()),
      ),
    );
  }

  Widget _buildEmptyState() {
    if (_isNotificationsTab) {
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

  Widget _buildList() {
    if (_isNotificationsTab) {
      final items = _notificationsList;
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return NotificationCard(
            type: NotificationCardType.notification,
            title: item.title,
            subtitle: item.subtitle,
            dateLabel: item.dateLabel,
          );
        },
      );
    }

    final items = _promotionsList;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        return NotificationCard(
          type: NotificationCardType.promotion,
          title: item.title,
          subtitle: item.subtitle,
          dateLabel: item.dateLabel,
          discountRateLabel: item.discountRateLabel,
          discountCode: item.discountCode,
          onCopyCode: () => _copyCode(item.discountCode),
        );
      },
    );
  }
}

class _NotificationItem {
  const _NotificationItem({
    required this.title,
    required this.subtitle,
    required this.dateLabel,
  });

  final String title;
  final String subtitle;
  final String dateLabel;
}

class _PromotionItem {
  const _PromotionItem({
    required this.title,
    required this.subtitle,
    required this.dateLabel,
    required this.discountRateLabel,
    required this.discountCode,
  });

  final String title;
  final String subtitle;
  final String dateLabel;
  final String discountRateLabel;
  final String discountCode;
}
