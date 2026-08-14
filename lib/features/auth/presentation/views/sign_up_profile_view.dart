import 'package:al_tayer_customer_app/app/router/route_names.dart';
import 'package:al_tayer_customer_app/core/services/profile_image_picker_service.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_title_subtitle.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up_profile/sign_up_profile_cubit.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/view_models/sign_up_profile/sign_up_profile_state.dart';
import 'package:al_tayer_customer_app/features/auth/presentation/widgets/profile_photo_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

class SignUpProfileView extends StatefulWidget {
  const SignUpProfileView({super.key});

  @override
  State<SignUpProfileView> createState() => _SignUpProfileViewState();
}

class _SignUpProfileViewState extends State<SignUpProfileView> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _inviteCodeController;
  final ProfileImagePickerService _profileImagePickerService =
      ProfileImagePickerService();
  var _isPickingImage = false;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _emailController = TextEditingController();
    _inviteCodeController = TextEditingController();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _inviteCodeController.dispose();
    super.dispose();
  }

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
        context.read<SignUpProfileCubit>().profileImageSelected(result.path);
      case ProfileImagePickStatus.cancelled:
        return;
      case ProfileImagePickStatus.permissionDenied:
        _showSnackBar(result.message!, type: AppSnackbarType.warning);
        openAppSettings();
      case ProfileImagePickStatus.failure:
        _showSnackBar(result.message!);
    }
  }

  void _showSnackBar(
    String message, {
    AppSnackbarType type = AppSnackbarType.error,
  }) {
    AppSnackbar.show(context, text: message, type: type);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: const AppBarLogoBack(),
        body: SafeArea(
          child: BlocConsumer<SignUpProfileCubit, SignUpProfileState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              if (state.status == SignUpProfileStatus.failure &&
                  state.errorMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
                return;
              }

              if (state.status == SignUpProfileStatus.success) {
                context.pushNamed(RouteNames.signUpPassword);
              }
            },
            builder: (context, state) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 32),
                    const AppTitleSubtitle(
                      title: 'تشرّفنا بمعرفتك ✨',
                      subtitle:
                          'اكتب اسمك الكامل وإيميلك، وما تنسى ترفع صورتك الشخصية لتثبت حسابك بشكل رسمي.',
                    ),
                    const SizedBox(height: 28),
                    ProfilePhotoPicker(
                      imagePath: state.profileImagePath,
                      onTap: _isPickingImage ? null : _pickProfileImage,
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
                            onChanged: context
                                .read<SignUpProfileCubit>()
                                .firstNameChanged,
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
                            onChanged: context
                                .read<SignUpProfileCubit>()
                                .lastNameChanged,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _emailController,
                      showLabel: false,
                      showSupportingText: false,
                      hintText: 'البريد الإلكتروني (اختياري)',
                      width: double.infinity,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: context
                          .read<SignUpProfileCubit>()
                          .emailChanged,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _inviteCodeController,
                      showLabel: false,
                      showSupportingText: false,
                      hintText: 'رمز الدعوة (اختياري)',
                      width: double.infinity,
                      onChanged: context
                          .read<SignUpProfileCubit>()
                          .inviteCodeChanged,
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      text: 'كمّل',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      textStyle: AppTextStyles.arabicBold18,
                      onPressed: state.isLoading
                          ? null
                          : () => context
                                .read<SignUpProfileCubit>()
                                .submitProfile(
                                  firstName: _firstNameController.text,
                                  lastName: _lastNameController.text,
                                  email: _emailController.text,
                                  inviteCode: _inviteCodeController.text,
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
