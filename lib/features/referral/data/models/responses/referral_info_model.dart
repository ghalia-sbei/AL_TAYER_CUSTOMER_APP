import 'package:al_tayer_customer_app/core/constants/app_store_links.dart';

class ReferralInfoModel {
  const ReferralInfoModel({
    required this.referralCode,
    required this.referrerRewardAmount,
    required this.newCustomerRewardAmount,
    required this.isEnabled,
    required this.currency,
    required this.currencyLabel,
    this.shareUrl,
    this.downloadUrl,
  });

  final String referralCode;
  final num referrerRewardAmount;
  final num newCustomerRewardAmount;
  final bool isEnabled;
  final String currency;
  final String currencyLabel;
  final String? shareUrl;
  final String? downloadUrl;

  String get referrerRewardAmountLabel => _formatAmount(referrerRewardAmount);

  String get newCustomerRewardAmountLabel =>
      _formatAmount(newCustomerRewardAmount);

  String get drawerBadgeText {
    if (referrerRewardAmount <= 0) return '';
    final amount = referrerRewardAmountLabel;
    final unit = currencyLabel.isNotEmpty ? currencyLabel : currency;
    return unit.isEmpty ? '+$amount' : '+$amount $unit';
  }

  String get inviteLink {
    final share = shareUrl?.trim();
    if (share != null && share.isNotEmpty) return share;
    final download = downloadUrl?.trim();
    if (download != null && download.isNotEmpty) return download;
    return AppStoreLinks.android;
  }

  String get inviteShareText {
    return 'انضم إلى تطبيق الطائر!\n'
        'رمز الدعوة: $referralCode\n\n'
        'حمّل التطبيق من هنا:\n'
        '$inviteLink';
  }

  factory ReferralInfoModel.fromJson(Map<String, dynamic> json) {
    return ReferralInfoModel(
      referralCode: (json['referral_code'] as String?) ?? '',
      referrerRewardAmount:
          _asNum(json['referrer_reward_amount']) ??
          _asNum(json['reward_amount']) ??
          0,
      newCustomerRewardAmount: _asNum(json['new_customer_reward_amount']) ?? 0,
      isEnabled: json['is_enabled'] as bool? ?? true,
      currency: (json['currency'] as String?) ?? '',
      currencyLabel: (json['currency_label'] as String?) ?? '',
      shareUrl: _asNonEmptyString(
        json['share_url'] ?? json['referral_link'] ?? json['invite_url'],
      ),
      downloadUrl: _asNonEmptyString(
        json['download_url'] ?? json['app_download_url'],
      ),
    );
  }

  static String _formatAmount(num value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toString();
  }

  static String? _asNonEmptyString(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static num? _asNum(dynamic value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value);
    return null;
  }
}
