import 'package:al_tayer_customer_app/features/favorite_drivers/data/models/responses/rating_distribution_model.dart';

class DriverDetailsModel {
  const DriverDetailsModel({
    required this.driverId,
    required this.fullName,
    this.driverNumber,
    this.avatarUrl,
    this.vehicleTypeId,
    this.vehicleType,
    this.averageRating = 0,
    this.ratingCount = 0,
    this.completedOrdersCount = 0,
    this.ratingDistribution = const [],
  });

  final int driverId;
  final String fullName;
  final String? driverNumber;
  final String? avatarUrl;
  final int? vehicleTypeId;
  final String? vehicleType;
  final double averageRating;
  final int ratingCount;
  final int completedOrdersCount;
  final List<RatingDistributionModel> ratingDistribution;

  String get vehicleLabel {
    final trimmed = vehicleType?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return 'سائق';
  }

  factory DriverDetailsModel.fromJson(Map<String, dynamic> json) {
    final distributionRaw = json['rating_distribution'];
    final distribution = <RatingDistributionModel>[];
    if (distributionRaw is List) {
      for (final item in distributionRaw) {
        if (item is Map<String, dynamic>) {
          distribution.add(RatingDistributionModel.fromJson(item));
        } else if (item is Map) {
          distribution.add(
            RatingDistributionModel.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return DriverDetailsModel(
      driverId: _asInt(json['driver_id']) ?? 0,
      fullName: (json['full_name'] as String?) ?? '',
      driverNumber: json['driver_number'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      vehicleTypeId: _asInt(json['vehicle_type_id']),
      vehicleType: json['vehicle_type'] as String?,
      averageRating: _asDouble(json['average_rating']) ?? 0,
      ratingCount: _asInt(json['rating_count']) ?? 0,
      completedOrdersCount: _asInt(json['completed_orders_count']) ?? 0,
      ratingDistribution: distribution,
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
