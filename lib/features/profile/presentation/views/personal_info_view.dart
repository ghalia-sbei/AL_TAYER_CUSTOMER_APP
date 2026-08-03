import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/services/profile_image_picker_service.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:al_tayer_customer_app/features/auth/data/services/auth_session_service.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/profile_photo_picker.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/personal_info/personal_info_cubit.dart';
import 'package:al_tayer_customer_app/features/profile/presentation/view_models/personal_info/personal_info_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

class PersonalInfoView extends StatefulWidget {
  const PersonalInfoView({super.key});

  @override
  State<PersonalInfoView> createState() => _PersonalInfoViewState();
}

class _PersonalInfoViewState extends State<PersonalInfoView> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _birthDateController;
  late final TextEditingController _genderController;

  final ProfileImagePickerService _profileImagePickerService =
      ProfileImagePickerService();
  final AuthSessionService _authSession = getIt<AuthSessionService>();

  String? _profileImagePath;
  var _isPickingImage = false;
  var _removeRemoteAvatar = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _birthDateController = TextEditingController();
    _genderController = TextEditingController();
    _authSession.addListener(_populateFromSession);
    _populateFromSession();
  }

  @override
  void dispose() {
    _authSession.removeListener(_populateFromSession);
    _firstNameController.dispose();
    _lastNameController.dispose();
    _birthDateController.dispose();
    _genderController.dispose();
    super.dispose();
  }

  void _populateFromSession() {
    final user = _authSession.currentUser;
    if (user == null) {
      return;
    }

    _firstNameController.text = user.firstName;
    _lastNameController.text = user.lastName;
    _birthDateController.text = user.birthDateDisplay ?? '';
    _genderController.text = user.genderLabel ?? '';

    if (mounted) {
      setState(() {});
    }
  }

  bool get _hasRemoteAvatar =>
      !_removeRemoteAvatar &&
      (_authSession.currentUser?.hasAvatar ?? false);

  bool get _hasDisplayedAvatar =>
      (_profileImagePath != null && _profileImagePath!.isNotEmpty) ||
      _hasRemoteAvatar;

  Future<void> _pickProfileImage() async {
    if (_isPickingImage) {
      return;
    }

    setState(() => _isPickingImage = true);

    final result = await _profileImagePickerService.pickFromGallery();

    if (!mounted) {
      return;
    }

    setState(() => _isPickingImage = false);

    switch (result.status) {
      case ProfileImagePickStatus.success:
        setState(() {
          _profileImagePath = result.path;
          _removeRemoteAvatar = false;
        });
      case ProfileImagePickStatus.cancelled:
        return;
      case ProfileImagePickStatus.permissionDenied:
        AppSnackbar.show(
          context,
          text: result.message!,
          type: AppSnackbarType.warning,
        );
        openAppSettings();
      case ProfileImagePickStatus.failure:
        AppSnackbar.show(
          context,
          text: result.message!,
          type: AppSnackbarType.error,
        );
    }
  }

  Future<void> _onClearAvatar() async {
    if (_profileImagePath != null && _profileImagePath!.isNotEmpty) {
      setState(() => _profileImagePath = null);
      return;
    }

    if (!_hasRemoteAvatar) {
      return;
    }

    await CustomDialog.show(
      context: context,
      title: 'حذف الصورة؟',
      subtitle: 'هل أنت متأكد من حذف صورتك الشخصية؟',
      primaryButtonText: 'تراجع',
      secondaryButtonText: 'حذف',
      secondaryButtonType: AppButtonType.primary,
      secondaryBackgroundColor: AppColors.error500,
      secondaryForegroundColor: AppColors.white,
      onPrimaryPressed: () {},
      onSecondaryPressed: () {
        setState(() => _removeRemoteAvatar = true);
        context.read<PersonalInfoCubit>().deleteAvatar();
      },
    );
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25),
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (picked != null) {
      final day = picked.day.toString().padLeft(2, '0');
      final month = picked.month.toString().padLeft(2, '0');
      _birthDateController.text = '$day/$month/${picked.year}';
    }
  }

  Future<void> _pickGender() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(
                    'ذكر',
                    style: AppTextStyles.arabicBold16,
                    textAlign: TextAlign.right,
                  ),
                  onTap: () => Navigator.pop(context, 'ذكر'),
                ),
                ListTile(
                  title: Text(
                    'أنثى',
                    style: AppTextStyles.arabicBold16,
                    textAlign: TextAlign.right,
                  ),
                  onTap: () => Navigator.pop(context, 'أنثى'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      _genderController.text = selected;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'المعلومات الشخصية',
          height: 80,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: BlocConsumer<PersonalInfoCubit, PersonalInfoState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.status == PersonalInfoStatus.failure &&
                  state.errorMessage != null) {
                setState(() => _removeRemoteAvatar = false);
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
                return;
              }

              if (state.status == PersonalInfoStatus.success &&
                  state.completedAction == PersonalInfoAction.update) {
                final message = (state.successMessage?.trim().isNotEmpty == true)
                    ? state.successMessage!.trim()
                    : 'تم تحديث ملفك الشخصي بنجاح.';

                // Replace stack with profile and pass the API message for the
                // green snackbar — more reliable than pop with sibling routes.
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!context.mounted) {
                    return;
                  }
                  context.goNamed(RouteNames.profile, extra: message);
                });
                return;
              }

              if (state.status == PersonalInfoStatus.success &&
                  state.completedAction == PersonalInfoAction.deleteAvatar) {
                setState(() {
                  _profileImagePath = null;
                  _removeRemoteAvatar = true;
                });
                context.read<PersonalInfoCubit>().resetStatus();
              }
            },
            builder: (context, state) {
              final displayedRemoteUrl =
                  _hasRemoteAvatar ? _authSession.currentUser?.avatar : null;

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    ProfilePhotoPicker(
                      imagePath: _profileImagePath,
                      imageUrl:
                          _profileImagePath == null ? displayedRemoteUrl : null,
                      onTap: state.isLoading || state.isDeletingAvatar
                          ? null
                          : _pickProfileImage,
                      onClear: !_hasDisplayedAvatar ||
                              state.isLoading ||
                              state.isDeletingAvatar
                          ? null
                          : _onClearAvatar,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _firstNameController,
                            showLabel: false,
                            showSupportingText: false,
                            hintText: 'الاسم الأول',
                            width: double.infinity,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            controller: _lastNameController,
                            showLabel: false,
                            showSupportingText: false,
                            hintText: 'الاسم الأخير',
                            width: double.infinity,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _PickerTextField(
                      controller: _birthDateController,
                      hintText: 'تاريخ الولادة',
                      iconAsset: AppAssets.textFieldDateIcon,
                      onTap: _pickBirthDate,
                    ),
                    const SizedBox(height: 16),
                    _PickerTextField(
                      controller: _genderController,
                      hintText: 'الجنس',
                      iconAsset: AppAssets.arrowIcon,
                      onTap: _pickGender,
                    ),
                    const SizedBox(height: 32),
                    AppButton(
                      text: 'تعديل',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: state.isLoading || state.isDeletingAvatar
                          ? null
                          : () => context
                              .read<PersonalInfoCubit>()
                              .submitProfile(
                                firstName: _firstNameController.text,
                                lastName: _lastNameController.text,
                                genderLabel: _genderController.text,
                                birthDateDisplay: _birthDateController.text,
                                avatarPath: _profileImagePath,
                              ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PickerTextField extends StatelessWidget {
  const _PickerTextField({
    required this.controller,
    required this.hintText,
    required this.iconAsset,
    required this.onTap,
  });

  final TextEditingController controller;
  final String hintText;
  final String iconAsset;
  final VoidCallback onTap;

  static const double _height = 48;
  static const double _paddingH = 12;
  static const double _iconSize = 20;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          AbsorbPointer(
            child: AppTextField(
              controller: controller,
              showLabel: false,
              showSupportingText: false,
              hintText: hintText,
              readOnly: true,
              width: double.infinity,
            ),
          ),
          Positioned(
            left: _paddingH,
            top: (_height - _iconSize) / 2,
            child: SvgPicture.asset(
              iconAsset,
              width: _iconSize,
              height: _iconSize,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
