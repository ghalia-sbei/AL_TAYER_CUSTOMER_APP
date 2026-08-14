class HomeArgs {
  const HomeArgs({
    this.showActiveOrder = false,
    this.lockLocations = false,
    this.lockSchedule = false,
  });

  final bool showActiveOrder;
  final bool lockLocations;
  final bool lockSchedule;
}
