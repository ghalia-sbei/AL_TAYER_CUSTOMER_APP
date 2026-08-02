import 'package:al_tayer_customer_app/core/widgets/app_text_field.dart';
import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:flutter/material.dart';

class InvoiceDialog {
  InvoiceDialog._();

  static Future<void> show({required BuildContext context}) {
    return CustomDialog.show(
      context: context,
      title: 'بدك الفاتورة لوين؟',
      subtitle: 'اختر الطريقة يلي بتناسبك لتستلم فيها كشف حساب وتكلفة طلبك.',
      primaryButtonText: 'تحميل كـ PDF',
      secondaryButtonText: 'إرسال للإيميل',
      onPrimaryPressed: () {
        // PDF download will be wired when the API is available.
      },
      onSecondaryPressed: () => _showEmailDialog(context: context),
    );
  }

  static Future<void> _showEmailDialog({required BuildContext context}) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => _InvoiceEmailDialog(onBack: () => show(context: context)),
    );
  }
}

class _InvoiceEmailDialog extends StatefulWidget {
  const _InvoiceEmailDialog({required this.onBack});

  final VoidCallback onBack;

  @override
  State<_InvoiceEmailDialog> createState() => _InvoiceEmailDialogState();
}

class _InvoiceEmailDialogState extends State<_InvoiceEmailDialog> {
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      title: 'أدخل بريدك الإلكتروني',
      subtitle:
          'اكتب الإيميل يلي بدك نبعتلك عليه نسخة الفاتورة الرسمية لهاد الطلب.',
      content: AppTextField(
        controller: _emailController,
        showLabel: false,
        showSupportingText: false,
        hintText: 'البريد الإلكتروني',
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.done,
        width: double.infinity,
      ),
      primaryButtonText: 'تأكيد',
      secondaryButtonText: 'عودة',
      contentSpacing: 16,
      onPrimaryPressed: () {
        // Send invoice email will be wired when the API is available.
      },
      onSecondaryPressed: widget.onBack,
    );
  }
}
