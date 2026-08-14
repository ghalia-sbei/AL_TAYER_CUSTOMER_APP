import 'package:al_tayer_customer_app/core/constants/app_assets.dart';
import 'package:al_tayer_customer_app/core/theme/app_colors.dart';
import 'package:al_tayer_customer_app/core/theme/app_text_styles.dart';
import 'package:al_tayer_customer_app/core/widgets/app_bars.dart';
import 'package:al_tayer_customer_app/core/widgets/app_button.dart';
import 'package:al_tayer_customer_app/core/widgets/app_snackbar.dart';
import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/features/settings/presentation/view_models/support_center/support_center_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

enum SupportTicketType {
  question('سؤال', 'question'),
  suggestion('اقتراح', 'suggestion'),
  complaint('شكوى', 'complaint'),
  issue('مشكلة', 'issue');

  const SupportTicketType(this.label, this.apiValue);

  final String label;
  final String apiValue;
}

class SupportCenterArgs {
  const SupportCenterArgs({
    this.lockTicketType,
    this.orderContextMessage,
  });

  /// When set, the ticket type selector is fixed and not changeable.
  final SupportTicketType? lockTicketType;

  /// When set, shows a read-only context field under the type selector.
  final String? orderContextMessage;

  bool get isOrderIssueMode =>
      lockTicketType != null || orderContextMessage != null;
}

class SupportCenterView extends StatefulWidget {
  const SupportCenterView({super.key, this.args = const SupportCenterArgs()});

  final SupportCenterArgs args;

  @override
  State<SupportCenterView> createState() => _SupportCenterViewState();
}

class _SupportCenterViewState extends State<SupportCenterView> {
  static const _maxContentLength = 500;

  late final TextEditingController _typeController;
  late final TextEditingController _orderContextController;
  late final TextEditingController _messageController;
  late SupportTicketType _selectedType;
  var _isTypeMenuOpen = false;

  bool get _isTypeLocked => widget.args.lockTicketType != null;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.args.lockTicketType ?? SupportTicketType.question;
    _typeController = TextEditingController(text: _selectedType.label);
    _orderContextController = TextEditingController(
      text: widget.args.orderContextMessage ?? '',
    );
    _messageController = TextEditingController();
    _messageController.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SupportCenterCubit>().loadContactInformation();
    });
  }

  @override
  void dispose() {
    _typeController.dispose();
    _orderContextController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  bool get _canSend => _messageController.text.trim().isNotEmpty;

  void _onSend() {
    if (!_canSend) return;
    context.read<SupportCenterCubit>().submit(
      ticketType: _selectedType.apiValue,
      content: _messageController.text,
    );
  }

  void _onMessageChanged(String value) {
    if (value.length <= _maxContentLength) return;
    _messageController.text = value.substring(0, _maxContentLength);
    _messageController.selection = TextSelection.collapsed(
      offset: _maxContentLength,
    );
  }

  @override
  Widget build(BuildContext context) {
    final messageLength = _messageController.text.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.gray100,
        appBar: AppBarTitleBack(
          title: 'مركز الدعم',
          backgroundColor: AppColors.gray100,
          onBackPressed: () => context.pop(),
        ),
        body: SafeArea(
          child: BlocConsumer<SupportCenterCubit, SupportCenterState>(
            listenWhen: (previous, current) =>
                previous.errorMessage != current.errorMessage ||
                previous.successMessage != current.successMessage,
            listener: (context, state) {
              if (state.errorMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.errorMessage!,
                  type: AppSnackbarType.error,
                );
                context.read<SupportCenterCubit>().clearMessages();
              } else if (state.successMessage != null) {
                AppSnackbar.show(
                  context,
                  text: state.successMessage!,
                  type: AppSnackbarType.success,
                );
                context.read<SupportCenterCubit>().clearMessages();
                _messageController.clear();
              }
            },
            builder: (context, state) {
              return Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TicketTypeSelector(
                          controller: _typeController,
                          selected: _selectedType,
                          isOpen: _isTypeMenuOpen,
                          locked: _isTypeLocked,
                          onToggle: () {
                            if (_isTypeLocked) return;
                            setState(() => _isTypeMenuOpen = !_isTypeMenuOpen);
                          },
                          onSelected: (type) {
                            setState(() {
                              _selectedType = type;
                              _typeController.text = type.label;
                              _isTypeMenuOpen = false;
                            });
                          },
                        ),
                        if (widget.args.orderContextMessage != null) ...[
                          const SizedBox(height: 12),
                          AppTextField(
                            controller: _orderContextController,
                            state: AppTextFieldState.filled,
                            showLabel: false,
                            showSupportingText: false,
                            hintText: '',
                            readOnly: true,
                            textColor: AppColors.gray950,
                            width: double.infinity,
                          ),
                        ],
                        const SizedBox(height: 12),
                        AppTextField(
                          controller: _messageController,
                          state: AppTextFieldState.enabled,
                          showLabel: false,
                          showSupportingText: true,
                          supportingText: '$messageLength/$_maxContentLength',
                          supportingTextAlign: TextAlign.left,
                          hintText: 'محتوى الرسالة',
                          minLines: 8,
                          maxLines: 10,
                          width: double.infinity,
                          onChanged: _onMessageChanged,
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          text: 'إرسال',
                          type: AppButtonType.primary,
                          size: AppButtonSize.large,
                          textStyle: AppTextStyles.arabicBold18,
                          isExpanded: true,
                          onPressed: _canSend && !state.isSubmitting
                              ? _onSend
                              : null,
                        ),
                        const SizedBox(height: 16),
                        const _OrDivider(),
                        const SizedBox(height: 16),
                        AppButton(
                          text: 'التواصل عبر واتساب',
                          type: AppButtonType.secondary,
                          size: AppButtonSize.large,
                          textStyle: AppTextStyles.arabicBold18,
                          isExpanded: true,
                          showIcon: true,
                          iconPosition: AppButtonIconPosition.left,
                          icon: SvgPicture.asset(
                            AppAssets.whatsappIcon,
                            width: 16,
                            height: 16,
                          ),
                          onPressed: state.isLoadingContacts
                              ? null
                              : () => context
                                  .read<SupportCenterCubit>()
                                  .openWhatsapp(),
                        ),
                        const SizedBox(height: 10),
                        AppButton(
                          text: 'التواصل عبر الايميل',
                          type: AppButtonType.secondary,
                          size: AppButtonSize.large,
                          textStyle: AppTextStyles.arabicBold18,
                          isExpanded: true,
                          showIcon: true,
                          iconPosition: AppButtonIconPosition.left,
                          icon: SvgPicture.asset(
                            AppAssets.emailButtonIcon,
                            width: 16,
                            height: 16,
                          ),
                          onPressed: state.isLoadingContacts
                              ? null
                              : () => context
                                  .read<SupportCenterCubit>()
                                  .openEmail(),
                        ),
                      ],
                    ),
                  ),
                  if (state.isSubmitting)
                    const Positioned.fill(
                      child: ColoredBox(
                        color: Color(0x33000000),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TicketTypeSelector extends StatelessWidget {
  const _TicketTypeSelector({
    required this.controller,
    required this.selected,
    required this.isOpen,
    required this.locked,
    required this.onToggle,
    required this.onSelected,
  });

  final TextEditingController controller;
  final SupportTicketType selected;
  final bool isOpen;
  final bool locked;
  final VoidCallback onToggle;
  final ValueChanged<SupportTicketType> onSelected;

  static const _radius = 12.0;

  @override
  Widget build(BuildContext context) {
    if (!isOpen || locked) {
      return GestureDetector(
        onTap: locked ? null : onToggle,
        behavior: HitTestBehavior.opaque,
        child: AbsorbPointer(
          child: AppTextField(
            controller: controller,
            state: AppTextFieldState.enabled,
            showLabel: false,
            showSupportingText: false,
            showLeftIcon: true,
            leftIcon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: AppColors.gray950,
            ),
            hintText: '',
            readOnly: true,
            textColor: AppColors.gray950,
            width: double.infinity,
          ),
        ),
      );
    }

    return Material(
      color: AppColors.white,
      elevation: 6,
      shadowColor: AppColors.gray950.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(_radius),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          border: Border.all(color: AppColors.gray200),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: onToggle,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(_radius),
              ),
              child: SizedBox(
                height: 48,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selected.label,
                          textAlign: TextAlign.right,
                          style: AppTextStyles.arabicRegular14.copyWith(
                            color: AppColors.gray950,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.keyboard_arrow_up_rounded,
                        size: 20,
                        color: AppColors.gray900,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.gray200),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final type in SupportTicketType.values)
                    _TicketTypeOption(
                      label: type.label,
                      isSelected: type == selected,
                      onTap: () => onSelected(type),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketTypeOption extends StatelessWidget {
  const _TicketTypeOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: isSelected ? Border.all(color: AppColors.primary500) : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.right,
                style: AppTextStyles.arabicRegular14.copyWith(
                  color: isSelected ? AppColors.primary500 : AppColors.gray950,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check, size: 16, color: AppColors.primary500),
          ],
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.gray400, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'أو',
            style: AppTextStyles.arabicRegular12.copyWith(
              color: AppColors.gray400,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.gray400, height: 1)),
      ],
    );
  }
}
