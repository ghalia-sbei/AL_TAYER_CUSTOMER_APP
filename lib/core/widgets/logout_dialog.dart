import 'package:al_tayer_customer_app/core/widgets/custom_dialog.dart';
import 'package:flutter/material.dart';

class LogoutDialog {
  LogoutDialog._();

  static Future<void> show({
    required BuildContext context,
    VoidCallback? onLogoutFromThisDevice,
    VoidCallback? onLogoutFromAllDevices,
  }) {
    return CustomDialog.show(
      context: context,
      title: 'رايح وتاركنا؟',
      subtitle:
          'متأكد بدك تسجّل خروجك من الحساب؟ فيك ترجع وتدخل ببياناتك بأي وقت بدك ياه.',
      primaryButtonText: 'خليني بالتطبيق',
      secondaryButtonText: 'تسجيل خروج',
      onSecondaryPressed: () => _showDeviceSelectionDialog(
        context: context,
        onLogoutFromThisDevice: onLogoutFromThisDevice,
        onLogoutFromAllDevices: onLogoutFromAllDevices,
      ),
    );
  }

  static Future<void> _showDeviceSelectionDialog({
    required BuildContext context,
    VoidCallback? onLogoutFromThisDevice,
    VoidCallback? onLogoutFromAllDevices,
  }) {
    return CustomDialog.show(
      context: context,
      title: 'من وين حابب تسجّل خروجك؟',
      subtitle:
          'حسابك مفتوح على أكثر من جهاز هلق. حابب تطلع من الموبايل هاد بس. ولا بدك تقفل الحساب وتطلع من كل الأجهزة الثانية كمان؟',
      primaryButtonText: 'من هاد الجهاز',
      secondaryButtonText: 'من كل الأجهزة',
      onPrimaryPressed: onLogoutFromThisDevice,
      onSecondaryPressed: onLogoutFromAllDevices,
    );
  }
}
