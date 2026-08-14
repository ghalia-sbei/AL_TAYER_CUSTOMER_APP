import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/primary_scroll_indicator.dart';
import 'package:al_tayer_customer_app/core/widgets/terms_of_use_content.dart';
import 'package:al_tayer_customer_app/features/settings/data/models/responses/terms_document_model.dart';
import 'package:al_tayer_customer_app/features/settings/data/repositories/settings_repository.dart';
import 'package:flutter/material.dart';

class AppPrivacyPolicyDialog extends StatefulWidget {
  const AppPrivacyPolicyDialog({super.key, required this.onAgree});

  final VoidCallback onAgree;

  @override
  State<AppPrivacyPolicyDialog> createState() => _AppPrivacyPolicyDialogState();
}

class _AppPrivacyPolicyDialogState extends State<AppPrivacyPolicyDialog> {
  final _scrollController = ScrollController();
  var _isLoading = true;
  String? _errorMessage;
  TermsDocumentModel? _terms;

  @override
  void initState() {
    super.initState();
    _loadTerms();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadTerms() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await getIt<SettingsRepository>().getSignupTerms();
    if (!mounted) return;

    result.fold(
      (failure) => setState(() {
        _isLoading = false;
        _errorMessage = failure.message;
      }),
      (terms) => setState(() {
        _isLoading = false;
        _terms = terms;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: BoxConstraints(maxHeight: maxHeight),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    'شروط الاستخدام',
                    style: AppTextStyles.arabicBold22.copyWith(
                      color: AppColors.gray950,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: _buildBody(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'أوافق',
                      type: AppButtonType.primary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      buttonHeight: 36,
                      borderRadius: 8,
                      horizontalPadding: 12,
                      onPressed: _terms == null
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              widget.onAgree();
                            },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: 'تراجع',
                      type: AppButtonType.secondary,
                      size: AppButtonSize.large,
                      isExpanded: true,
                      buttonHeight: 36,
                      borderRadius: 8,
                      horizontalPadding: 12,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const SizedBox(
        height: 160,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return SizedBox(
        height: 160,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: AppTextStyles.arabicRegular14.copyWith(
                  color: AppColors.gray700,
                ),
              ),
              const SizedBox(height: 12),
              AppButton(
                text: 'إعادة المحاولة',
                type: AppButtonType.primary,
                size: AppButtonSize.large,
                isExpanded: false,
                buttonHeight: 36,
                borderRadius: 8,
                onPressed: _loadTerms,
              ),
            ],
          ),
        ),
      );
    }

    final sections = _terms?.sections ?? const [];
    if (sections.isEmpty) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'لا توجد شروط متاحة حالياً',
            style: AppTextStyles.arabicRegular14.copyWith(
              color: AppColors.gray500,
            ),
          ),
        ),
      );
    }

    return PrimaryScrollIndicator(
      controller: _scrollController,
      child: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsetsDirectional.only(start: 12),
        child: TermsOfUseContent(sections: sections),
      ),
    );
  }
}
