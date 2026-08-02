import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/location_form_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/select_location_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/widgets/location_card.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/widgets/my_location_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SelectLocationView extends StatefulWidget {
  const SelectLocationView({
    super.key,
    this.args = const SelectLocationArgs(searchHint: 'نقطة التعبئة'),
  });

  final SelectLocationArgs args;

  @override
  State<SelectLocationView> createState() => _SelectLocationViewState();
}

class _SelectLocationViewState extends State<SelectLocationView> {
  /// Temporary preview state — wire to real location permission later.
  var _locationServiceState = MyLocationCardState.enabled;

  static const _currentLocationAddress =
      'سبيئة فيلات شرقية، جانب حديقة زهور اللوتس';

  static const _savedLocations = [
    _LocationItem(
      title: 'البيت 1',
      subtitle: 'الرياض، طريق السيالة',
      floorBuilding: 'الطابق 2',
      phone: '944123456',
      contactName: 'أحمد',
      isDefault: true,
    ),
    _LocationItem(
      title: 'البيت 1',
      subtitle: 'الرياض، طريق السيالة',
      floorBuilding: 'الطابق 1',
      phone: '944654321',
      contactName: 'سارة',
    ),
    _LocationItem(
      title: 'البيت 1',
      subtitle: 'الرياض، طريق السيالة',
    ),
  ];

  static const _recentLocations = [
    _LocationItem(
      title: 'البيت 1',
      subtitle: 'الرياض، طريق السيالة',
      isRecent: true,
    ),
    _LocationItem(
      title: 'البيت 1',
      subtitle: 'الرياض، طريق السيالة',
      isRecent: true,
    ),
  ];

  Future<void> _openAddLocation(LocationFormArgs args) async {
    await context.pushNamed(RouteNames.addLocation, extra: args);
  }

  void _onLocationServiceTap() {
    if (_locationServiceState == MyLocationCardState.loading) return;

    if (_locationServiceState == MyLocationCardState.disabled) {
      setState(() => _locationServiceState = MyLocationCardState.loading);
      Future<void>.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        if (_locationServiceState != MyLocationCardState.loading) return;
        setState(() => _locationServiceState = MyLocationCardState.enabled);
      });
      return;
    }

    _openAddLocation(
      const LocationFormArgs(
        formattedAddress: _currentLocationAddress,
      ),
    );
  }

  void _onLocationCardTap(_LocationItem item) {
    _openAddLocation(
      LocationFormArgs(
        name: item.title,
        formattedAddress: item.subtitle,
        floorBuilding: item.floorBuilding,
        phone: item.phone,
        contactName: item.contactName,
        isDefault: item.isDefault,
        saveAddress: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarSearchBack(
          hintText: widget.args.searchHint,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: ListView(
            clipBehavior: Clip.none,
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            children: [
              MyLocationCard(
                state: _locationServiceState,
                address: _currentLocationAddress,
                onTap: _onLocationServiceTap,
              ),
              const SizedBox(height: 12),
              LocationCard(
                title: 'عناويني',
                iconAsset: AppAssets.locationCardLocationIcon,
                showActions: false,
                showArrow: true,
                onTap: () => context.pushNamed(RouteNames.myLocations),
                onArrowTap: () => context.pushNamed(RouteNames.myLocations),
              ),
              const SizedBox(height: 16),
              for (final item in _savedLocations) ...[
                LocationCard(
                  title: item.title,
                  subtitle: item.subtitle,
                  iconAsset: AppAssets.locationCardBookmarkFilledIcon,
                  showCaption: item.isDefault,
                  showActions: false,
                  showArrow: true,
                  onTap: () => _onLocationCardTap(item),
                ),
                const SizedBox(height: 16),
              ],
              for (final item in _recentLocations) ...[
                LocationCard(
                  title: item.title,
                  subtitle: item.subtitle,
                  iconAsset: AppAssets.locationCardHistoryIcon,
                  showActions: false,
                  showArrow: true,
                  onTap: () => _onLocationCardTap(item),
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationItem {
  const _LocationItem({
    required this.title,
    required this.subtitle,
    this.floorBuilding,
    this.phone,
    this.contactName,
    this.isDefault = false,
    this.isRecent = false,
  });

  final String title;
  final String subtitle;
  final String? floorBuilding;
  final String? phone;
  final String? contactName;
  final bool isDefault;
  final bool isRecent;
}
