class DriverDetailsArgs {
  const DriverDetailsArgs({
    required this.name,
    this.imageUrl,
    this.licenseTag = 'VB***1',
    this.rating = 4,
    this.maxRating = 5,
    this.ordersCount = 1202,
    this.vehicleLabel = 'شاحنة كبيرة',
  });

  final String name;
  final String? imageUrl;
  final String licenseTag;
  final double rating;
  final int maxRating;
  final int ordersCount;
  final String vehicleLabel;
}
