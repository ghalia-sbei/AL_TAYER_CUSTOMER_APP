import 'dart:async';

import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/services/device_location_service.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/features/locations/data/models/responses/place_suggestion_model.dart';
import 'package:al_tayer_customer_app/features/locations/data/repositories/locations_repository.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/location_form_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/my_locations_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/select_location_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/selected_location_result.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/widgets/location_card.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/widgets/my_location_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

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
  static const _resolvingLabel = 'يتم تحديد الموقع';

  final LocationsRepository _locationsRepository =
      getIt<LocationsRepository>();
  late final TextEditingController _searchController;

  var _locationServiceState = MyLocationCardState.disabled;
  String? _currentAddress;
  LatLng? _currentLatLng;
  int? _currentGovernorateId;

  Timer? _searchDebounce;
  int _searchRequestId = 0;
  var _isSearching = false;
  List<PlaceSuggestionModel> _suggestions = const [];

  bool get _showSuggestions => _searchController.text.trim().length >= 2;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(_onSearchTextChanged);
    _initLocationService();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchTextChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchTextChanged() {
    setState(() {});
  }

  Future<void> _initLocationService() async {
    final status = await Permission.locationWhenInUse.status;
    if (!status.isGranted) return;
    await _loadCurrentLocation(openOnSuccess: false);
  }

  Future<void> _loadCurrentLocation({required bool openOnSuccess}) async {
    setState(() => _locationServiceState = MyLocationCardState.loading);

    final target = await DeviceLocationService.getCurrentPosition();
    if (!mounted) return;
    if (target == null) {
      setState(() => _locationServiceState = MyLocationCardState.disabled);
      AppSnackbar.show(
        context,
        text: 'تعذر تحديد موقعك الحالي. تأكد أن خدمة الموقع مفعّلة.',
        type: AppSnackbarType.error,
      );
      return;
    }

    final result = await _locationsRepository.reverseGeocode(
      latitude: target.latitude,
      longitude: target.longitude,
    );
    if (!mounted) return;

    result.fold(
      (_) {
        _currentLatLng = target;
        _currentAddress = null;
        _currentGovernorateId = null;
        setState(() => _locationServiceState = MyLocationCardState.enabled);
      },
      (place) {
        _currentLatLng = LatLng(
          place.latitude != 0 ? place.latitude : target.latitude,
          place.longitude != 0 ? place.longitude : target.longitude,
        );
        _currentAddress = place.formattedAddress;
        _currentGovernorateId = place.governorateId;
        setState(() => _locationServiceState = MyLocationCardState.enabled);
      },
    );

    if (openOnSuccess && mounted) {
      await _openCurrentLocation();
    }
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      setState(() {
        _suggestions = const [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _runPlaceSearch(trimmed);
    });
  }

  Future<void> _runPlaceSearch(String query) async {
    final requestId = ++_searchRequestId;
    final result = await _locationsRepository.searchPlaces(query);
    if (!mounted || requestId != _searchRequestId) return;

    result.fold(
      (failure) {
        setState(() {
          _isSearching = false;
          _suggestions = const [];
        });
        AppSnackbar.show(
          context,
          text: failure.message,
          type: AppSnackbarType.error,
        );
      },
      (suggestions) {
        setState(() {
          _isSearching = false;
          _suggestions = suggestions;
        });
      },
    );
  }

  Future<void> _handleMapExit(LocationMapExit? exit) async {
    if (exit == null || !mounted) return;

    final confirmed = exit.confirmed;
    if (confirmed != null && widget.args.isOrderStop) {
      context.pop(confirmed);
      return;
    }

    final preview = exit.previewAddress?.trim();
    if (preview != null &&
        preview.isNotEmpty &&
        preview != _resolvingLabel) {
      _searchController.text = preview;
      _searchController.selection = TextSelection.collapsed(
        offset: preview.length,
      );
      _onSearchChanged(preview);
    }
  }

  Future<void> _openAddLocation(LocationFormArgs args) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final exit = await context.pushNamed<LocationMapExit>(
      RouteNames.addLocation,
      extra: args,
    );
    if (!mounted) return;
    await _handleMapExit(exit);
  }

  Future<void> _openMyLocations() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await context.pushNamed<SelectedLocationResult>(
      RouteNames.myLocations,
      extra: const MyLocationsArgs(selectForOrderStop: true),
    );
    if (result != null && mounted && widget.args.isOrderStop) {
      context.pop(result);
    }
  }

  Future<void> _onLocationServiceTap() async {
    if (_locationServiceState == MyLocationCardState.loading) return;

    if (_locationServiceState == MyLocationCardState.disabled) {
      final status = await Permission.locationWhenInUse.request();
      if (!mounted) return;
      if (!status.isGranted) {
        AppSnackbar.show(
          context,
          text: 'يلزم السماح بالوصول للموقع لاستخدام موقعك الحالي',
          type: AppSnackbarType.warning,
        );
        return;
      }
      await _loadCurrentLocation(openOnSuccess: true);
      return;
    }

    await _openCurrentLocation();
  }

  Future<void> _openCurrentLocation() {
    final target = _currentLatLng;
    return _openAddLocation(
      LocationFormArgs(
        isOrderStop: widget.args.isOrderStop,
        lockSearch: true,
        formattedAddress: _currentAddress,
        latitude: target?.latitude,
        longitude: target?.longitude,
        governorateId: _currentGovernorateId,
      ),
    );
  }

  Future<void> _onSuggestionTap(PlaceSuggestionModel suggestion) {
    return _openAddLocation(
      LocationFormArgs(
        isOrderStop: widget.args.isOrderStop,
        lockSearch: true,
        placeId: suggestion.placeId,
        formattedAddress: suggestion.description,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        resizeToAvoidBottomInset: false,
        appBar: AppBarSearchBack(
          controller: _searchController,
          hintText: widget.args.searchHint,
          onBackPressed: () => context.pop(),
          onChanged: _onSearchChanged,
        ),
        body: SafeArea(
          child: _showSuggestions
              ? _buildSuggestionsBody()
              : ListView(
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  children: [
                    MyLocationCard(
                      state: _locationServiceState,
                      address: _currentAddress,
                      onTap: _onLocationServiceTap,
                    ),
                    const SizedBox(height: 12),
                    LocationCard(
                      title: 'عناويني',
                      iconAsset: AppAssets.locationCardLocationIcon,
                      showActions: false,
                      showArrow: true,
                      onTap: _openMyLocations,
                      onArrowTap: _openMyLocations,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildSuggestionsBody() {
    if (_isSearching && _suggestions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_suggestions.isEmpty) {
      return Center(
        child: Text(
          'لا توجد نتائج',
          style: AppTextStyles.arabicRegular14.copyWith(
            color: AppColors.gray400,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: _suggestions.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final suggestion = _suggestions[index];
        return Material(
          color: AppColors.white,
          child: ListTile(
            title: Text(
              suggestion.description,
              textAlign: TextAlign.right,
              style: AppTextStyles.arabicRegular14.copyWith(
                color: AppColors.gray950,
              ),
            ),
            onTap: () => _onSuggestionTap(suggestion),
          ),
        );
      },
    );
  }
}
