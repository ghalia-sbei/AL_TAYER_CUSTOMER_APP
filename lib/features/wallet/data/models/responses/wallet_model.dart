class WalletModel {
  const WalletModel({required this.balance, required this.currency});

  final String balance;
  final String currency;

  String get currencyLabel => currency == 'SYP' ? 'ل.س' : currency;

  String get balanceLabel => '${_formatAmount(balance)} $currencyLabel';

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      balance: (json['balance'] as String?) ?? '0',
      currency: (json['currency'] as String?) ?? '',
    );
  }

  static String _formatAmount(String raw) {
    final value = double.tryParse(raw);
    if (value == null) return raw;
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }
}
