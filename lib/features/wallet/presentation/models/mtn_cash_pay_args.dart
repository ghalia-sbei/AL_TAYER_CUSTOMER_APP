class MtnCashPayArgs {
  const MtnCashPayArgs({required this.amount});

  final int amount;

  int get tax => (amount * 0.01).round().clamp(0, amount);

  int get total => amount + tax;
}
