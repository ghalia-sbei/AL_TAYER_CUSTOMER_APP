import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/core/widgets/empty_component.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/location_form_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/widgets/location_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MyLocationsView extends StatefulWidget {
  const MyLocationsView({super.key});

  @override
  State<MyLocationsView> createState() => _MyLocationsViewState();
}

class _MyLocationsViewState extends State<MyLocationsView> {
  late final List<_LocationItem> _locations = [
    const _LocationItem(
      title: 'البيت 1',
      subtitle: 'الرياض، طريق السبالة',
      floor: 'الطابق الرابع - شقة 12',
      phone: '933456789',
      contactName: 'عبدالله إدريس',
      searchAddress: 'سيينة فيلات شرقية، جانب حديقة زهور اللوتس',
      isDefault: true,
    ),
    const _LocationItem(
      title: 'البيت 1',
      subtitle: 'الرياض، طريق السبالة',
      floor: 'الطابق الرابع - شقة 12',
      phone: '933456789',
      contactName: 'عبدالله إدريس',
      searchAddress: 'سيينة فيلات شرقية، جانب حديقة زهور اللوتس',
    ),
    const _LocationItem(
      title: 'البيت 1',
      subtitle: 'الرياض، طريق السبالة',
      floor: 'الطابق الرابع - شقة 12',
      phone: '933456789',
      contactName: 'عبدالله إدريس',
      searchAddress: 'سيينة فيلات شرقية، جانب حديقة زهور اللوتس',
    ),
  ];

  bool get _isEmpty => _locations.isEmpty;

  void _openEditLocation(_LocationItem location) {
    context.pushNamed(
      RouteNames.addLocation,
      extra: LocationFormArgs(
        isEdit: true,
        searchAddress: location.searchAddress,
        name: location.title,
        floor: location.floor,
        phone: location.phone,
        contactName: location.contactName,
        isDefault: location.isDefault,
      ),
    );
  }

  void _showDeleteLocationDialog(int index) {
    CustomDialog.show(
      context: context,
      title: 'متأكد بدك تحذفه؟',
      subtitle:
          'إذا حذفت هاد العنوان، رح يلغى من قائمة عناوينك المفضلة ورح تحتاج ترجع تحدده ع الخريطة يدوي بالطلبات الجاية.',
      primaryButtonText: 'خلّي العنوان',
      secondaryButtonText: 'حذف',
      secondaryButtonType: AppButtonType.secondary,
      secondaryForegroundColor: AppColors.error500,
      secondaryBorderColor: AppColors.error500,
      secondaryBackgroundColor: AppColors.white,
      textAlign: TextAlign.right,
      onPrimaryPressed: () {},
      onSecondaryPressed: () {
        setState(() => _locations.removeAt(index));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'عناويني',
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: LocationCard(
                  title: 'إضافة عنوان',
                  iconAsset: AppAssets.locationCardMapPointIcon,
                  showCaption: false,
                  showArrow: true,
                  showActions: false,
                  onTap: () => context.pushNamed(RouteNames.addLocation),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _isEmpty ? _buildEmptyState() : _buildLocationsList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: EmptyComponent(
        iconAsset: AppAssets.emptyLocationsIcon,
        text: 'ما في عناوين',
        text2:
            'عناوينك المتكررة لسه مو موجودة هون. ضيف هلق الأماكن يلي بتشحن إلها دايماً لتسهّل وتسرّع طلباتك الجاية.',
        button: false,
      ),
    );
  }

  Widget _buildLocationsList() {
    return ListView.separated(
      clipBehavior: Clip.none,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      itemCount: _locations.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final location = _locations[index];
        return LocationCard(
          title: location.title,
          subtitle: location.subtitle,
          state: location.isDefault
              ? LocationCardState.defaultState
              : LocationCardState.saved,
          showCaption: location.isDefault,
          showActions: true,
          showArrow: false,
          onEdit: () => _openEditLocation(location),
          onDelete: () => _showDeleteLocationDialog(index),
        );
      },
    );
  }
}

class _LocationItem {
  const _LocationItem({
    required this.title,
    required this.subtitle,
    this.floor = '',
    this.phone = '',
    this.contactName = '',
    this.searchAddress = '',
    this.isDefault = false,
  });

  final String title;
  final String subtitle;
  final String floor;
  final String phone;
  final String contactName;
  final String searchAddress;
  final bool isDefault;
}
