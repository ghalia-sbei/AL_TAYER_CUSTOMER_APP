import 'package:al_tayer_customer_app/features/orders/data/models/order_model.dart';

class OrdersPageModel {
  const OrdersPageModel({
    required this.currentPage,
    required this.perPage,
    required this.lastPage,
    required this.total,
    required this.orders,
  });

  final int currentPage;
  final int perPage;
  final int lastPage;
  final int total;
  final List<OrderModel> orders;

  bool get hasMore => currentPage < lastPage;

  factory OrdersPageModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final orders = <OrderModel>[];
    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map<String, dynamic>) {
          orders.add(OrderModel.fromJson(item));
        }
      }
    }

    return OrdersPageModel(
      currentPage: _asInt(json['current_page']) ?? 1,
      perPage: _asInt(json['per_page']) ?? 20,
      lastPage: _asInt(json['last_page']) ?? 1,
      total: _asInt(json['total']) ?? 0,
      orders: orders,
    );
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
