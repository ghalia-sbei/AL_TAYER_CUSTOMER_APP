class RateDriverArgs {
  const RateDriverArgs({
    required this.driverId,
    this.driverName,
    this.driverAvatarUrl,
  });

  final int driverId;
  final String? driverName;
  final String? driverAvatarUrl;
}
