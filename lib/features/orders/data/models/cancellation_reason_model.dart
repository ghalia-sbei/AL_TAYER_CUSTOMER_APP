class CancellationReasonModel {
  const CancellationReasonModel({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory CancellationReasonModel.fromJson(Map<String, dynamic> json) {
    return CancellationReasonModel(
      id: _asInt(json['id']) ?? 0,
      name: (json['name'] as String?)?.trim() ?? '',
    );
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class CancellationReasonsGroupedModel {
  const CancellationReasonsGroupedModel({
    this.noLongerNeedService = const [],
    this.modifyOrder = const [],
  });

  final List<CancellationReasonModel> noLongerNeedService;
  final List<CancellationReasonModel> modifyOrder;

  factory CancellationReasonsGroupedModel.fromJson(Map<String, dynamic> json) {
    final root = json['cancellation_reasons'];
    final map = root is Map<String, dynamic>
        ? root
        : root is Map
            ? Map<String, dynamic>.from(root)
            : json;

    return CancellationReasonsGroupedModel(
      noLongerNeedService: _parseList(map['no_longer_need_service']),
      modifyOrder: _parseList(map['modify_order']),
    );
  }

  static List<CancellationReasonModel> _parseList(dynamic raw) {
    if (raw is! List) return const [];
    final items = <CancellationReasonModel>[];
    for (final item in raw) {
      if (item is Map<String, dynamic>) {
        items.add(CancellationReasonModel.fromJson(item));
      } else if (item is Map) {
        items.add(
          CancellationReasonModel.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }
    return items;
  }
}
