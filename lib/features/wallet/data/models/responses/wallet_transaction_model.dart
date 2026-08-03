class WalletTransactionModel {
  const WalletTransactionModel({
    required this.id,
    required this.type,
    required this.typeLabel,
    required this.direction,
    required this.directionLabel,
    required this.amount,
    required this.balanceAfter,
    this.referenceNumber,
    this.description,
    this.createdAt,
  });

  final int id;
  final String type;
  final String typeLabel;
  final String direction;
  final String directionLabel;
  final String amount;
  final String balanceAfter;
  final String? referenceNumber;
  final String? description;
  final String? createdAt;

  bool get isCredit => direction == 'credit';

  String get displayDescription {
    final desc = description?.trim();
    if (desc != null && desc.isNotEmpty) return desc;

    final reference = referenceNumber?.trim();
    if (reference != null && reference.isNotEmpty) {
      return '$typeLabel · $reference';
    }
    return typeLabel;
  }

  String amountLabel({String currencyLabel = 'ل.س'}) {
    final formatted = _formatAmount(amount);
    final sign = isCredit ? '+' : '-';
    return '$sign$formatted $currencyLabel';
  }

  String get dateLabel {
    final raw = createdAt?.trim();
    if (raw == null || raw.isEmpty) return '';

    final datePart = raw.split(' ').first;
    final parts = datePart.split('-');
    if (parts.length == 3) {
      final year = parts[0];
      final month = int.tryParse(parts[1]);
      final day = int.tryParse(parts[2]);
      if (month != null && day != null) {
        return '$day/$month/$year';
      }
    }

    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    final local = parsed.toLocal();
    return '${local.day}/${local.month}/${local.year}';
  }

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) {
    return WalletTransactionModel(
      id: _asInt(json['id']) ?? 0,
      type: (json['type'] as String?) ?? '',
      typeLabel: (json['type_label'] as String?) ?? '',
      direction: (json['direction'] as String?) ?? '',
      directionLabel: (json['direction_label'] as String?) ?? '',
      amount: (json['amount'] as String?) ?? '0',
      balanceAfter: (json['balance_after'] as String?) ?? '0',
      referenceNumber: json['reference_number'] as String?,
      description: json['description'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String _formatAmount(String raw) {
    final value = double.tryParse(raw);
    if (value == null) return raw;
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }
}
