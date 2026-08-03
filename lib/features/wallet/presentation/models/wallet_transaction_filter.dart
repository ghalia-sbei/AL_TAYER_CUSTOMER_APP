enum WalletTransactionFilter {
  all('الكل'),
  hold('حجز', type: 'hold'),
  release('إلغاء حجز', type: 'release'),
  capture('خصم نهائي', type: 'capture'),
  forfeit('مصادرة', type: 'forfeit'),
  debitType('خصم', type: 'debit'),
  creditType('إيداع', type: 'credit'),
  refund('استرجاع', type: 'refund'),
  adjustment('تعديل', type: 'adjustment'),
  incoming('وارد', direction: 'credit'),
  outgoing('صادر', direction: 'debit');

  const WalletTransactionFilter(this.label, {this.type, this.direction});

  final String label;
  final String? type;
  final String? direction;

  static const valuesInUi = WalletTransactionFilter.values;
}
