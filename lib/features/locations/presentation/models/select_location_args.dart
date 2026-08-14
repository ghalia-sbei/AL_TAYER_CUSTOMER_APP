class SelectLocationArgs {
  const SelectLocationArgs({
    required this.searchHint,
    this.isOrderStop = true,
    this.stopType = 'pickup',
  });

  final String searchHint;
  final bool isOrderStop;
  final String stopType;
}
