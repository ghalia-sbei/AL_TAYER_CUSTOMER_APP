import 'dart:ui' as ui;

import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/services/device_location_service.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/models/location_form_args.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/add_location/add_location_cubit.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/view_models/add_location/add_location_state.dart';
import 'package:al_tayer_customer_app/features/locations/presentation/widgets/address_details_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class AddLocationView extends StatefulWidget {
  const AddLocationView({super.key, this.args = const LocationFormArgs()});

  final LocationFormArgs args;

  @override
  State<AddLocationView> createState() => _AddLocationViewState();
}

class _AddLocationViewState extends State<AddLocationView> {
  static const _defaultTarget = LatLng(33.5138, 36.2765);
  static const _pinMarkerId = MarkerId('selected_location');
  static const _pinLogicalSize = 48.0;

  late final TextEditingController _searchController;
  late final TextEditingController _nameController;
  late final TextEditingController _floorController;
  late final TextEditingController _phoneController;
  late final TextEditingController _contactNameController;

  GoogleMapController? _mapController;
  BitmapDescriptor? _pinIcon;
  LatLng _pinPosition = _defaultTarget;
  var _ignoreNextCameraIdle = false;
  var _mapReady = false;
  var _isDraggingPin = false;
  var _sheetExpanded = false;
  var _saveAddress = false;

  @override
  void initState() {
    super.initState();
    final args = widget.args;
    _searchController = TextEditingController(
      text: args.formattedAddress ?? args.initialSearchQuery ?? '',
    );
    _nameController = TextEditingController(text: args.name ?? '');
    _floorController = TextEditingController(text: args.floorBuilding ?? '');
    _phoneController = TextEditingController(
      text: _localPhoneDigits(args.phone),
    );
    _contactNameController = TextEditingController(text: args.contactName ?? '');
    _saveAddress = args.saveAddress;
    _sheetExpanded = args.isOrderStop;
    if (args.latitude != null && args.longitude != null) {
      _pinPosition = LatLng(args.latitude!, args.longitude!);
    }
    _loadPinIcon();
    final searchQuery = args.initialSearchQuery?.trim();
    if (searchQuery != null && searchQuery.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<AddLocationCubit>().submitSearch(searchQuery);
      });
    }
  }

  static String _localPhoneDigits(String? phone) {
    if (phone == null || phone.isEmpty) return '';
    var digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('963')) digits = digits.substring(3);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return digits;
  }

  static String _fullPhone(String local) {
    final digits = local.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('963')) return '+$digits';
    return '+963$digits';
  }

  bool get _pinMovedFromArgs {
    final args = widget.args;
    if (args.latitude == null || args.longitude == null) return true;
    const epsilon = 0.00008;
    return (_pinPosition.latitude - args.latitude!).abs() > epsilon ||
        (_pinPosition.longitude - args.longitude!).abs() > epsilon;
  }

  Future<void> _onConfirmPressed() async {
    final cubit = context.read<AddLocationCubit>();
    if (!widget.args.isOrderStop) {
      cubit.submit(label: _nameController.text);
      return;
    }

    final localPhone = _localPhoneDigits(_phoneController.text);
    if (localPhone.length != 9) {
      if (!_sheetExpanded) {
        setState(() => _sheetExpanded = true);
      }
      AppSnackbar.show(
        context,
        text: 'يجب أن يتكون رقم الهاتف من 9 أرقام',
        type: AppSnackbarType.error,
      );
      return;
    }

    final existingId = !widget.args.isEdit &&
            widget.args.id != null &&
            !_pinMovedFromArgs
        ? widget.args.id
        : null;

    if (cubit.state.isDefault && !_saveAddress) {
      setState(() => _saveAddress = true);
    }

    final result = await cubit.submitOrderStop(
      label: _nameController.text,
      contactName: _contactNameController.text,
      contactPhone: _fullPhone(_phoneController.text),
      additionalDetails: _floorController.text,
      saveAddress: _saveAddress,
      existingSavedAddressId: existingId,
    );
    if (!mounted || result == null) return;
    _pop(result);
  }

  void _unfocus() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _pop([Object? result]) {
    _unfocus();
    if (!mounted) return;
    context.pop(result);
  }

  @override
  void dispose() {
    _mapController = null;
    _searchController.dispose();
    _nameController.dispose();
    _floorController.dispose();
    _phoneController.dispose();
    _contactNameController.dispose();
    super.dispose();
  }

  Future<void> _loadPinIcon() async {
    final pictureInfo = await vg.loadPicture(
      SvgAssetLoader(AppAssets.mapPointIcon),
      null,
    );
    try {
      final dpr =
          ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 3.0;
      final width = (_pinLogicalSize * dpr).round();
      final height = (_pinLogicalSize * dpr).round();

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.scale(width / pictureInfo.size.width);
      canvas.drawPicture(pictureInfo.picture);
      final image = await recorder.endRecording().toImage(width, height);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (!mounted || byteData == null) return;
      setState(() {
        _pinIcon = BitmapDescriptor.bytes(
          byteData.buffer.asUint8List(),
          imagePixelRatio: dpr,
        );
      });
    } finally {
      pictureInfo.picture.dispose();
    }
  }

  Set<Marker> get _markers => {
        Marker(
          markerId: _pinMarkerId,
          position: _pinPosition,
          icon: _pinIcon ?? BitmapDescriptor.defaultMarker,
          anchor: const Offset(0.5, 1),
          draggable: true,
          onDragStart: (_) {
            _isDraggingPin = true;
          },
          onDragEnd: (LatLng position) {
            _isDraggingPin = false;
            setState(() => _pinPosition = position);
            context.read<AddLocationCubit>().onPinMoved(
                  latitude: position.latitude,
                  longitude: position.longitude,
                );
          },
        ),
      };

  Future<void> _animateTo(LatLng target, {double zoom = 16}) async {
    final controller = _mapController;
    if (controller == null) return;

    _ignoreNextCameraIdle = true;
    setState(() => _pinPosition = target);
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: target, zoom: zoom),
      ),
    );
  }

  Future<void> _goToMyLocation() async {
    final cubit = context.read<AddLocationCubit>();

    final permission = await Permission.locationWhenInUse.request();
    if (!permission.isGranted) {
      if (!mounted) return;
      AppSnackbar.show(
        context,
        text: 'يلزم السماح بالوصول للموقع لاستخدام موقعك الحالي',
        type: AppSnackbarType.warning,
      );
      return;
    }

    try {
      final target = await DeviceLocationService.getCurrentPosition();
      if (target == null) {
        if (!mounted) return;
        AppSnackbar.show(
          context,
          text: 'تعذر تحديد موقعك الحالي. تأكد أن خدمة الموقع مفعّلة.',
          type: AppSnackbarType.error,
        );
        return;
      }

      await _animateTo(target);
      await cubit.onPinMoved(
        latitude: target.latitude,
        longitude: target.longitude,
      );
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.show(
        context,
        text: 'تعذر تحديد موقعك الحالي',
        type: AppSnackbarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AddLocationCubit>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Positioned.fill(
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _pinPosition,
                  zoom: 14,
                ),
                markers: _markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                compassEnabled: false,
                onMapCreated: (controller) {
                  _mapController = controller;
                  _mapReady = true;
                  final state = cubit.state;
                  if (state.latitude != null && state.longitude != null) {
                    _animateTo(LatLng(state.latitude!, state.longitude!));
                  } else {
                    cubit.onPinMoved(
                      latitude: _defaultTarget.latitude,
                      longitude: _defaultTarget.longitude,
                    );
                  }
                },
                onCameraIdle: () {
                  if (_ignoreNextCameraIdle) {
                    _ignoreNextCameraIdle = false;
                  }
                },
                onTap: (LatLng position) {
                  cubit.hideSuggestions();
                  setState(() => _pinPosition = position);
                  cubit.onPinMoved(
                    latitude: position.latitude,
                    longitude: position.longitude,
                  );
                },
              ),
            ),
            Positioned.fill(
              child: BlocConsumer<AddLocationCubit, AddLocationState>(
                listenWhen: (previous, current) =>
                    previous.status != current.status ||
                    previous.errorMessage != current.errorMessage ||
                    previous.successMessage != current.successMessage ||
                    previous.formattedAddress != current.formattedAddress ||
                    previous.latitude != current.latitude ||
                    previous.longitude != current.longitude,
                listener: (context, state) {
                  if (state.formattedAddress != null &&
                      _searchController.text != state.formattedAddress) {
                    _searchController.text = state.formattedAddress!;
                  }

                  if (state.latitude != null &&
                      state.longitude != null &&
                      _mapReady &&
                      !_isDraggingPin) {
                    final next = LatLng(state.latitude!, state.longitude!);
                    const epsilon = 0.00008;
                    final movedFar =
                        (next.latitude - _pinPosition.latitude).abs() >
                            epsilon ||
                        (next.longitude - _pinPosition.longitude).abs() >
                            epsilon;
                    if (movedFar) {
                      _animateTo(next);
                    }
                  }

                  if (state.errorMessage != null) {
                    AppSnackbar.show(
                      context,
                      text: state.errorMessage!,
                      type: AppSnackbarType.error,
                    );
                    context.read<AddLocationCubit>().clearMessages();
                  } else if (state.status == AddLocationStatus.success) {
                    AppSnackbar.show(
                      context,
                      text: state.successMessage ?? 'تم بنجاح',
                      type: AppSnackbarType.success,
                    );
                    _pop(true);
                  }
                },
                builder: (context, state) {
                  final media = MediaQuery.of(context);
                  final keyboardInset = media.viewInsets.bottom;
                  final searchBarHeight =
                      media.padding.top + 56 + 16;
                  final maxSheetHeight = (media.size.height -
                          keyboardInset -
                          searchBarHeight -
                          8)
                      .clamp(200.0, media.size.height);

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: AppBarSearchBack(
                    controller: _searchController,
                    hintText: 'ابحث عن عنوان...',
                    onBackPressed: _pop,
                    onSubmitted: cubit.submitSearch,
                  ),
                ),
                if (state.isResolvingLocation)
                  const Positioned(
                    top: 100,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(10),
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (state.showSuggestions && state.suggestions.isNotEmpty)
                  Positioned(
                    top: 100,
                    left: 16,
                    right: 16,
                    child: Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.white,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 240),
                        child: ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: state.suggestions.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final suggestion = state.suggestions[index];
                            return ListTile(
                              title: Text(
                                suggestion.description,
                                textAlign: TextAlign.right,
                                style: AppTextStyles.arabicRegular14.copyWith(
                                  color: AppColors.gray950,
                                ),
                              ),
                              onTap: () {
                                _unfocus();
                                _searchController.text = suggestion.description;
                                cubit.selectSuggestion(
                                  placeId: suggestion.placeId,
                                  description: suggestion.description,
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 20,
                  bottom: (widget.args.isOrderStop
                          ? (_sheetExpanded ? 420 : 220)
                          : 280) +
                      keyboardInset,
                  child: keyboardInset > 0
                      ? const SizedBox.shrink()
                      : _MyLocationButton(onPressed: _goToMyLocation),
                ),
                if (_sheetExpanded && widget.args.isOrderStop)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _unfocus();
                        setState(() => _sheetExpanded = false);
                      },
                      child: const ColoredBox(color: Color(0x73000000)),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: keyboardInset,
                  child: MediaQuery.removeViewInsets(
                    context: context,
                    removeBottom: true,
                    child: AddressDetailsSheet(
                      maxHeight: maxSheetHeight,
                      nameController: _nameController,
                    floorController: _floorController,
                    phoneController: _phoneController,
                    contactNameController: _contactNameController,
                    showStopContactFields: widget.args.isOrderStop,
                    isDefault: state.isDefault,
                    saveAddress: _saveAddress,
                    isExpanded: _sheetExpanded,
                    onExpandedChanged: (value) {
                      setState(() => _sheetExpanded = value);
                    },
                    onDefaultChanged: (value) {
                      cubit.setDefault(value);
                      if (widget.args.isOrderStop && value && !_saveAddress) {
                        setState(() => _saveAddress = true);
                      }
                    },
                    onSaveAddressChanged: (value) {
                      setState(() => _saveAddress = value);
                    },
                    isSubmitting: state.isSubmitting,
                    onSubmitPressed: state.isSubmitting
                        ? null
                        : _onConfirmPressed,
                    ),
                  ),
                ),
              ],
            );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyLocationButton extends StatelessWidget {
  const _MyLocationButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: AppColors.gray950.withValues(alpha: 0.12),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 64,
          height: 64,
          child: Center(
            child: SvgPicture.asset(
              AppAssets.fabLocationIcon,
              width: 32,
              height: 32,
            ),
          ),
        ),
      ),
    );
  }
}
