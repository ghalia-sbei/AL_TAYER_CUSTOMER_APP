class CargoCategoryModel {
  const CargoCategoryModel({required this.id, required this.name});

  final int id;
  final String name;

  factory CargoCategoryModel.fromJson(Map<String, dynamic> json) {
    return CargoCategoryModel(
      id: (json['id'] is int)
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,
      name: (json['name'] as String?) ?? '',
    );
  }
}
